function Invoke-SNOWWebRequest {

    <#
    .SYNOPSIS
        A generic way to make rest calls to servicenow API's
    .DESCRIPTION
        A wrapper for Invoke-WebRequest & RestMethod that leverages authentication set with Set-SNOWAuth, provides support for proxy auth and also handles rate limiting (if set with -HandleRateLimiting on Set-SNOWAuth).
        Relative URIs are resolved against the instance set with Set-SNOWAuth.
        Transient failures (502, 503, 504, and timeouts / connection failures for non POST requests) are retried with a backoff (see -MaxRetries on Set-SNOWAuth).
        Error messages returned by ServiceNow are included in any errors. A failed request writes a single non-terminating error (attributed to the PSSnow command that was called) and returns nothing, use -ErrorAction Stop to throw instead.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWWebRequest
    .EXAMPLE
        $Response = Invoke-SNOWWebRequest -UseRestMethod -uri "api/now/v2/table/sys_user?sysparm_limit=1"
    .EXAMPLE
        $Body = @{first_name="john";last_name="smith"} | ConvertTo-json
        $Headers = @{"Content-Type"="application/json"}
        $Response = Invoke-SNOWWebRequest -UseRestMethod -uri "api/now/v2/table/sys_user" -Method "POST" -Body $Body -Headers $Headers
    #>    

    [cmdletbinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        #An absolute URI or one relative to the instance, e.g api/now/v2/table/incident
        $URI,
        [ValidateSet(
            'Default',
            'Delete',
            'Get',
            'Head',
            'Merge',
            'Options',
            'Patch',
            'Post',
            'Put',
            'Trace'
        )]
        #The HTTP method
        [string]$Method = "Get",
        #Additional request headers (authentication is added automatically)
        [hashtable]$Headers,
        #The request body
        [object]$Body,
        #The content type of the request body
        [string]$ContentType,
        #Saves the response body to this file
        [string]$OutFile,
        #Sends the content of this file as the request body
        [string]$InFile,
        #Transfer-encoding header value
        [string]$TransferEncoding,
        #Returns the response when -OutFile is used
        [switch]$PassThru,
        #Overrides the timeout set with Set-SNOWAuth for this call
        [int]$WebCallTimeoutSeconds = $Script:SNOWAuth.WebCallTimeoutSeconds,
        [ValidateRange(0, 10)]
        [int]
        #Overrides the retry count set with Set-SNOWAuth for this call
        $MaxRetries,
        #Uses Invoke-RestMethod (parsed response) instead of Invoke-WebRequest (raw response with headers)
        [switch]$UseRestMethod,
        #Adds headers without validation (PS Core only)
        [switch]$SkipHeaderValidation
    )

    Begin {
        Assert-SNOWAuth

        if($URI -notmatch '^https?://'){
            $PSBoundParameters.URI = "$($script:SNOWAuth.BaseURL)/$($URI.TrimStart('/'))"
        }

        #? Scripted REST APIs (e.g CI/CD and Change Management) reject a POST without a JSON content type (415), even when all parameters are in the query string
        if($Method -in @('Post','Put','Patch') -and -not $PSBoundParameters.ContainsKey('Body') -and -not $InFile){
            $PSBoundParameters.Body = '{}'
            if(-not $ContentType -and -not ($Headers -and $Headers.ContainsKey('Content-Type'))){
                $PSBoundParameters.ContentType = 'application/json'
            }
        }

        if(-not $PSBoundParameters.ContainsKey('MaxRetries')){
            $MaxRetries = if($null -ne $script:SNOWAuth.MaxRetries){ $script:SNOWAuth.MaxRetries }else{ 3 }
        }

        #? Timeout properties
        if($WebCallTimeoutSeconds -gt 0){
            if($PSVersionTable.PSVersion -ge [version]"7.4"){
                #? ConnectionTimeoutSeconds covers waiting for the response (e.g an unresponsive instance), OperationTimeoutSeconds covers stalls while reading it
                $TimeoutSplat = @{
                    ConnectionTimeoutSeconds = $WebCallTimeoutSeconds
                    OperationTimeoutSeconds  = $WebCallTimeoutSeconds
                }
            }else{
                $TimeoutSplat = @{
                    TimeoutSec = $WebCallTimeoutSeconds
                }
            }
        }else{
            $TimeoutSplat = @{}
        }

        #? Proxy Auth
        if($script:SNOWAuth.ProxyAuth){
            $ProxyAuth = $script:SNOWAuth.ProxyAuth
        }else{
            $ProxyAuth = @{}
        }

        #? Headers
        if($Headers){
            $PSBoundParameters.Headers = (Get-AuthHeader) + $Headers
        }else{
            $PSBoundParameters.Headers = (Get-AuthHeader)
        }

        #? Version Control
        if($PSVersionTable.PSEdition -eq "Desktop" -and $SkipHeaderValidation.IsPresent){
            Write-Warning "PSVersion 5.1 does not support -SkipHeaderValidation. Omitting parameter."
            [Void]$PSBoundParameters.Remove('SkipHeaderValidation')
        }

        #? Cleanup
        # Remove all non standard properties from passthrough params
        [Void]$PSBoundParameters.Remove('WebCallTimeoutSeconds')
        [Void]$PSBoundParameters.Remove('MaxRetries')
        [Void]$PSBoundParameters.Remove('UseRestMethod')
        foreach($CommonParameter in [System.Management.Automation.PSCmdlet]::CommonParameters){
            [Void]$PSBoundParameters.Remove($CommonParameter)
        }

        # Removes GUI and increases performance
        $ProgressPreference = "SilentlyContinue"
    }

    Process {
        $CallParameters = @{} + $PSBoundParameters + $ProxyAuth + $TimeoutSplat
        $CallParameters.UseBasicParsing = $true

        $Attempt = 0
        Do{
            #? Isolated so handled failures (e.g retries) are not added to the caller's -ErrorVariable
            $Call = Invoke-SNOWIsolatedRequest -Parameters $CallParameters -UseRestMethod:$UseRestMethod.IsPresent -FailureHeaders 'X-RateLimit-Rule','X-RateLimit-Limit','X-RateLimit-Reset'
            if(-not $Call.Failed){
                $Call.Response
                break
            }
            $ErrorRecord = $Call.ErrorRecord
            $StatusCode = $Call.StatusCode

            if($StatusCode -eq 429){
                $RateLimitRule = $Call.Headers.'X-RateLimit-Rule'
                $RateLimitLimit = $Call.Headers.'X-RateLimit-Limit'

                #X-RateLimit-Reset is a unix timestamp (UTC)
                $ResetTime = 0
                [void][double]::TryParse("$($Call.Headers.'X-RateLimit-Reset')", [ref]$ResetTime)
                $RateLimitResetTime = [datetime]::new(1970, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc).AddSeconds($ResetTime).ToLocalTime()
                #? Whole seconds, e.g 00:34:39 rather than 00:34:38.9713900
                $RateLimitResetDuration = [TimeSpan]::FromSeconds([Math]::Max(0, [Math]::Ceiling((New-TimeSpan -Start (Get-Date) -End $RateLimitResetTime).TotalSeconds)))

                if($Script:SNOWAuth.HandleRatelimiting){
                    Write-Warning "Rate limit hit, only $RateLimitLimit requests allowed per hour (Rule: $RateLimitRule), cooling off for $RateLimitResetDuration"
                    Start-Sleep -Seconds ($RateLimitResetDuration.TotalSeconds + 1)
                    continue
                }
                Write-SNOWError ([System.Management.Automation.ErrorRecord]::new(
                    [System.Exception]::new("Rate limit hit, only $RateLimitLimit requests allowed per hour (Rule: $RateLimitRule). Duration until reset: $RateLimitResetDuration (at $($RateLimitResetTime.ToString('HH:mm:ss'))). Use -HandleRateLimiting on Set-SNOWAuth to automatically wait and retry. [$URI]", $ErrorRecord.Exception),
                    'SNOWRateLimit', [System.Management.Automation.ErrorCategory]::LimitsExceeded, $PSBoundParameters.URI
                ))
                return
            }

            #? Retry transient failures. Timeouts and connection failures are not retried for POST as the record may already have been created.
            $IsTransient = $StatusCode -in @(502,503,504) -or (
                $StatusCode -eq 0 -and
                $Method -ne 'Post' -and
                $ErrorRecord.Exception.GetType().Name -in @('WebException','HttpRequestException','TimeoutException','TaskCanceledException')
            )
            if($IsTransient -and $Attempt -lt $MaxRetries){
                $Attempt++
                $Delay = [Math]::Pow(2, $Attempt)
                Write-Warning "$($ErrorRecord.Exception.Message) Retrying in $Delay seconds (attempt $Attempt of $MaxRetries)."
                Start-Sleep -Seconds $Delay
                continue
            }

            #? Include the error message returned by ServiceNow, e.g "Invalid table" or ACL failures
            $Message = $ErrorRecord.Exception.Message
            $ErrorJson = $Call.Json
            $SNOWError = $ErrorJson.error
            #? The CI/CD API returns errors in result.error, or only in result.status_message (e.g "Missing parameter: ..."), instead of error.message
            if(-not $SNOWError.message -and $ErrorJson.result -and ($ErrorJson.result.error -is [string] -or $ErrorJson.result.status_message -is [string])){
                $CICDMessage = @($ErrorJson.result.error, $ErrorJson.result.status_message | Where-Object { "$_".Trim() })[0]
                $CICDDetail = @($ErrorJson.result.status_detail | Where-Object { "$_".Trim() -and "$_" -ne $CICDMessage })[0]
                $SNOWError = [PSCustomObject]@{ message = $CICDMessage; detail = $CICDDetail }
            }
            if($SNOWError.message){
                $Message = "$Message ServiceNow: $($SNOWError.message)"
                if($SNOWError.detail){
                    $Message = "$Message ($($SNOWError.detail))"
                }
                #? Returned when an API does not exist on the instance, e.g the plugin that provides it is not installed
                if($SNOWError.message -eq 'Requested URI does not represent any resource'){
                    $Message = "$Message. This API may not be available on the instance, check the plugin that provides it is installed and active."
                }
            }
            #? Non-terminating, so a failed request returns nothing and the calling command carries on with the next pipeline item
            Write-SNOWError ([System.Management.Automation.ErrorRecord]::new(
                [System.Exception]::new("$Message [$URI]", $ErrorRecord.Exception),
                'SNOWWebRequestFailed', [System.Management.Automation.ErrorCategory]::InvalidOperation, $PSBoundParameters.URI
            ))
            return
        }While($true)
    }
}
