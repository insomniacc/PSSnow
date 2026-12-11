function Invoke-SNOWRestMethod {

    <#
    .SYNOPSIS
        A generic way to make rest calls to servicenow API's [deprecated]
    .DESCRIPTION
        A wrapper for Invoke-RestMethod that utilizes authentication set with Set-SNOWAuth [deprecated]
    .NOTES
        !This function is deprecated and has been left in for backward compatibility. Please use Invoke-SNOWWebRequest instead.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWRestMethod
    .EXAMPLE
        $Response = Invoke-SNOWRestMethod -uri "api/now/v2/table/sys_user?sysparm_limit=1"
    .EXAMPLE
        $Body = @{first_name="john";last_name="smith"} | ConvertTo-json
        $Headers = @{"Content-Type"="application/json"}
        $Response = Invoke-SNOWRestMethod -uri "api/now/v2/table/sys_user" -Method "POST" -Body $Body -Headers $Headers
    #>    

    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        #An absolute URI or one relative to the instance, e.g api/now/v2/table/incident
        $Uri,
        [Parameter()]
        [ValidateSet(
            'DEFAULT',
            'HEAD',
            'MERGE',
            'OPTIONS',
            'TRACE',
            'GET',
            'PATCH',
            'POST',
            'PUT',
            'DELETE'
        )]
        [string]
        #The HTTP method
        $Method,
        [Parameter()]
        [object]
        #The request body
        $Body,
        [Parameter()]
        [Hashtable]
        #Additional request headers (authentication is added automatically)
        $Headers   
    )

    Begin {}
    Process {
        $RestMethodSplat = @{
            URI     = $URI
            Headers = $Headers
        }

        if($Method){
            $RestMethodSplat['Method'] = $Method
        }

        if($Body){
            $RestMethodSplat['Body'] = $Body
        }
        
        Invoke-SNOWWebRequest -UseRestMethod @RestMethodSplat
    }
}