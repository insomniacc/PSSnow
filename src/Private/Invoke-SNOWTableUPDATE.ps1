function Invoke-SNOWTableUPDATE {
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory)]
        [hashtable]
        $Parameters,
        [Parameter(Mandatory)]
        [string]
        $Table
    )
    
    BEGIN {
        $BaseURL = "api/now/v2/table/$Table"
        $DefaultParameterList = Import-DefaultParamSet -TemplateFunction "Set-SNOWObject" -AsStringArray -IncludeCommon
        $UpdateParameters = @($Parameters.GetEnumerator() | Where-Object {$_.Key -notin $DefaultParameterList})
    }
    
    PROCESS {
        $URI = "$BaseURL/$($Parameters.Sys_ID)"

        #? sysparm_input_display_value
        if($Parameters.ContainsKey('InputDisplayValue')){
            $URI = "$URI`?sysparm_input_display_value=$($Parameters.InputDisplayValue.ToString().ToLower())"
        }

        #? Create BODY
        #Combine properties hashtable with any additional parameters (a copy is made so the caller's hashtable is not modified)
        #Named parameters take precedence over the same key in -Properties
        $Body = @{}
        if($Parameters.Properties){
            $Body += $Parameters.Properties
        }
        foreach($Property in $UpdateParameters){
            $Body[$Property.Key] = $Property.Value
        }

        $Body = Format-Hashtable -Hashtable $Body -KeysToLowerCase
        $Body = $Body | ConvertTo-Json -Depth 10 -Compress

        if($Parameters.AsBatchRequest.IsPresent -or $script:SNOWBatchMode){
            return (ConvertTo-BatchRequest -URI $URI -Method 'PATCH' -Body $Body -ExcludeResponseHeaders)
        }
        
        #? API Call
        if($PSVersionTable.PSEdition -eq "Core" -and $VerbosePreference -eq "Continue"){
            Write-Verbose $URI
        }

        if($PSCmdlet.ShouldProcess("$table/$($Parameters.Sys_ID)","UPDATE")){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"

            if($Response -and $Parameters.PassThru.IsPresent){
                Return $Response.Result
            }
        }
       
    }
}


