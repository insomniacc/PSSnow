function Invoke-SNOWTableDELETE {
    [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
    param (
        [Parameter(Mandatory)]
        [string]
        $table,
        [Parameter(Mandatory)]
        [hashtable]
        $Parameters
    )
    
    BEGIN {
        $Parameters = Format-Hashtable -Hashtable $Parameters -KeysToLowerCase
        $BaseURL = "api/now/v2/table/$Table/"
    }
    
    PROCESS {
        $URI = "$BaseURL$($Parameters.sys_id)"

        #? sysparm_query_no_domain
        if($Parameters.ContainsKey('RestrictDomain')){
            $URI = "$URI`?sysparm_query_no_domain=$($Parameters.RestrictDomain.ToString().ToLower())"
        }
        
        if($Parameters.asbatchrequest.IsPresent -or $script:SNOWBatchMode){
            return (ConvertTo-BatchRequest -URI $URI -Method 'DELETE' -ExcludeResponseHeaders)
        }

        if($PSCmdlet.ShouldProcess($URI,'DELETE')){
            #? A successful delete returns an empty body, which would otherwise be written to the output as a blank line
            [void](Invoke-SNOWWebRequest -UseRestMethod -Method "DELETE" -URI $URI)
        }
       
    }
}