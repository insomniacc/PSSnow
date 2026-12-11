function Invoke-SNOWBatch {
    <#
    .SYNOPSIS
        Allows for multiple requests to be made via the ServiceNow Batch API
    .DESCRIPTION
        Supported table operations can be wrapped with this command, instead of calls being made, all the requests will be grouped and sent to the batch api to be processed in parallel.
        This lightens API usage but also speeds up much lager calls against lots of records.
    .INPUTS
        An array of 'requests'. These can be collected from supported commands by either issuing the -AsBatchRequest parameter or simply wrapping those commands with Invoke-SNOWBatch -scriptblock { <supported commands go here> }
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWBatch
    .LINK
        https://docs.servicenow.com/csh?topicname=batch-api.html&version=latest
    .EXAMPLE
        $Response = Invoke-SNOWBatch -scriptblock {
        1..500 | ForEach-Object {
                $num = $_
                $Properties = @{
                    user_name = "bruce.wayne$num"
                    title = "Director"
                    first_name = "Bruce"
                    last_name = "Wayne"
                    Department = "Finance"
                    active = $false
                    email = "Bruce$num@WayneIndustries.com"
                    employee_number = "0000$num"
                }
                New-SNOWUser @Properties -Verbose
            }
        }
        $Response.serviced_requests | Group-Object -Property status_text
        Creates 500 users in the sys_user table called bruce.wayne, instead of making 500 calls, the requests are split into batches of 150 (default) at a time.
    .EXAMPLE
        $Response = Invoke-SNOWBatch -scriptblock {
        1..100 | ForEach-Object {
                $num = $_
                $Properties = @{
                    user_name = "bruce.wayne$num"
                    title = "Director"
                    first_name = "Bruce"
                    last_name = "Wayne"
                    Department = "Finance"
                    active = $false
                    email = "Bruce$num@WayneIndustries.com"
                    employee_number = "0000$num"
                }
                New-SNOWUser @Properties -Verbose
            }
        } -BatchSize 50  -Parallel
        $Response.serviced_requests | Group-Object -Property status_text
        Creates 100 users in the sys_user table called bruce.wayne, only 2 API calls (batches) are made to do this, both in parallel.
    .EXAMPLE
        $UsersToDisable = Get-SNOWUser -active $true -department "Product Management"
        $SNOWRequests = $UsersToDisable | Set-SNOWUser -active $false -AsBatchRequest
        Invoke-SNOWBatch -Requests $SNOWRequests
        Gets all the active users from a specific department, creates requests (as an array) to disable them all, passes that array into the Invoke-SNOWBatch to make the calls via the Batch API.
    .EXAMPLE
        function Disable-Users($UserNames){
            Invoke-SNOWBatch -ScriptBlock {
                foreach($UserName in $UserNames){
                    Get-SNOWUser -user_name $UserName -Fields sys_id | Set-SNOWUser -active $false
                }
            }
        }
        The scriptblock runs in the caller's scope, so local variables can be used. Supported commands (New/Set/Remove table commands, New-SNOWAttachment, New-SNOWImport) are batched, any other commands (e.g Get-SNOWUser) run as normal.
    .NOTES
        Failed requests within a batch (status code 400 or above) are written as errors, the full response is still returned.
        Requests that ServiceNow could not process within a batch (unserviced_requests, e.g due to size or time limits) are resubmitted up to -MaxRetries times.
        -Parallel uses Invoke-Parallel by RamblingCookieMonster: https://github.com/RamblingCookieMonster/PowerShell/blob/master/Invoke-Parallel.ps1
    #> 

    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory,ParameterSetName='Requests')]
        #Requests can be gathered from supporting commands with -AsBatchRequest
        $Requests,
        [Parameter(Mandatory,ParameterSetName='ScriptBlock')]
        [scriptblock]
        #This can be used to wrap supported commands in a scriptblock. Instead of making individual calls they will be automatically grouped and sent to the batch API.
        $ScriptBlock,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #How many requests should go into each batch. Too high and the calls could timeout.
        $BatchSize = 150,
        [Parameter()]
        [switch]
        #Batch calls will be made in parallel
        $Parallel,
        [Parameter(DontShow)]
        [int]
        [ValidateRange(1, 20)]
        #How many parallel calls to make against the Batch API
        $Threads = 3,
        [Parameter()]
        [ValidateRange(0, 10)]
        [int]
        #How many times requests that were not serviced (unserviced_requests) are resubmitted
        $MaxRetries = 2
    )

    begin {
        $URI = "api/now/v1/batch"
        # This will be used as an identifier across split batches
        $BatchGUID = (New-Guid).Guid
        $ModuleManifest = Join-Path $MyInvocation.MyCommand.Module.ModuleBase "PSSnow.psd1"
    }

    process {
        if($PSCmdlet.ParameterSetName -eq 'ScriptBlock'){
            #? The scriptblock is invoked as is (in the caller's scope), supported commands return batch requests while batch mode is set
            $script:SNOWBatchMode = $true
            try{
                $Requests = & $ScriptBlock
            }finally{
                $script:SNOWBatchMode = $false
            }
        }

        #? Only keep batch requests, any other output (e.g from Get commands in the scriptblock) is discarded
        $Requests = @($Requests | Where-Object { $_ -is [hashtable] -and $_.ContainsKey('id') -and $_.ContainsKey('url') -and $_.ContainsKey('method') })
        if($Requests.Count -eq 0){
            Write-Warning "There are no batch requests to submit."
            return
        }

        if(-not $PSCmdlet.ShouldProcess("$($Requests.Count) Requests in $([Math]::Ceiling($Requests.Count/$BatchSize)) Batches", $PsCmdlet.MyInvocation.InvocationName)){
            return
        }

        $Attempt = 0
        Do{
            #? Split the requests into batches
            $Batches = for($Offset = 0; $Offset -lt $Requests.Count; $Offset += $BatchSize){
                [PSCustomObject]@{
                    batch_request_id = "PSSnow BATCH $($Offset/$BatchSize) ($BatchGUID)"
                    #? Array slices rather than Select-Object -First, which adds a StopUpstreamCommandsException to -ErrorVariable on PS 5.1
                    rest_requests    = @($Requests[$Offset..([Math]::Min($Offset + $BatchSize, $Requests.Count) - 1)])
                }
            }

            $Responses = if(@($Batches).Count -gt 1 -and $Parallel.IsPresent){
                $Batches | Invoke-Parallel -Throttle $Threads -Verbose:$False -ScriptBlock {
                    Import-Module $using:ModuleManifest
                    $using:SNOWAuth | Set-SNOWAuth
                    $Body = $_ | ConvertTo-Json -Depth 10 -Compress
                    Invoke-SNOWWebRequest -UseRestMethod -URI $using:URI -Method 'POST' -Body $Body -ContentType 'application/json;charset=utf-8' -Verbose:$false
                }
            }else{
                foreach($Batch in $Batches){
                    Write-Verbose "Submitting $($Batch.batch_request_id)"
                    $Body = $Batch | ConvertTo-Json -Depth 10 -Compress
                    Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method 'POST' -Body $Body -ContentType 'application/json;charset=utf-8' -Verbose:$false
                }
            }

            $Unserviced = @()
            foreach($Response in $Responses){
                foreach($ServicedRequest in $Response.serviced_requests){
                    #Some responses (e.g DELETE) have no body
                    if($ServicedRequest.body -is [string]){
                        $DecodedBody = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($ServicedRequest.body))
                        #? A response cut short by the batch output size limit (status 500) is partial JSON followed by an error, it is kept as text
                        #Checked before parsing, as a caught parse error would still be added to the caller's -ErrorVariable
                        if($ServicedRequest.status_code -lt 400 -or $DecodedBody -match '^\s*\{\s*"error"'){
                            try{
                                $ServicedRequest.body = ConvertFrom-JSON -InputObject $DecodedBody -ErrorAction Stop
                            }catch{
                                $ServicedRequest.body = $DecodedBody
                            }
                        }else{
                            $ServicedRequest.body = $DecodedBody
                        }
                    }
                    if($ServicedRequest.status_code -ge 400){
                        $Request = $Requests | Where-Object {$_.id -eq $ServicedRequest.id}
                        $BodyMessage = if($ServicedRequest.body -is [string] -and $ServicedRequest.body -match '"error":\{"message":"([^"]+)"[^{]*$'){ $Matches[1] }else{ $ServicedRequest.body.error.message }
                        $Reason = @(@($BodyMessage, $ServicedRequest.error_message, $ServicedRequest.status_text) | Where-Object {$_})[0]
                        Write-Error "Batch request $($ServicedRequest.id) [$($Request.method) $($Request.url)] failed with status $($ServicedRequest.status_code): $Reason" -TargetObject $ServicedRequest
                    }
                }
                $Unserviced += @($Response.unserviced_requests | Where-Object {$_})
                $Response
            }

            #? Resubmit any requests that ServiceNow did not get to (size or time limits)
            if($Unserviced.Count -gt 0){
                $Requests = @($Requests | Where-Object {$_.id -in $Unserviced})
                if($Attempt -lt $MaxRetries){
                    Write-Warning "$($Unserviced.Count) request(s) were not serviced, resubmitting (attempt $($Attempt + 1) of $MaxRetries)"
                }else{
                    Write-Error "$($Unserviced.Count) request(s) were not serviced after $MaxRetries retries: $($Unserviced -join ', ')"
                }
            }
            $Attempt++
        }While($Unserviced.Count -gt 0 -and $Attempt -le $MaxRetries)
    }
}
