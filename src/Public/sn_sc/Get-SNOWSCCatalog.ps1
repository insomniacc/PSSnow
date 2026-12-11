function Get-SNOWSCCatalog {
    <#
    .SYNOPSIS
        Retrieves service catalogs
    .DESCRIPTION
        Returns a list of catalogs, or a specific catalog, using the Service Catalog API
    .OUTPUTS
        PSCustomObject. The catalog record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalog
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWSCCatalog -Text "Service"
        Returns all catalogs containing the text 'Service'
    .EXAMPLE
        Get-SNOWSCCatalog -Sys_ID "e0d08b13c3330100c8b837659bba8fb4"
        Returns a specific catalog
    #>
    [CmdletBinding(DefaultParameterSetName='List')]
    param(
        [Parameter(Mandatory, ParameterSetName='Catalog', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of a catalog
        $Sys_ID,
        [Parameter(ParameterSetName='List')]
        [string]
        #Text to search for in catalog titles
        $Text,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of catalogs to return
        $Limit,
        [Parameter()]
        [ValidateSet("desktop","mobile","both")]
        [string]
        #UI view for which to render the data
        $View
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/catalogs"
    }
    Process {
        $URI = if($Sys_ID){ "$BaseURL/$Sys_ID" }else{ $BaseURL }
        $QueryParameters = @{
            sysparm_text  = $Text
            sysparm_limit = $(if($Limit){ $Limit })
            sysparm_view  = $View
        }
        $URI = ConvertTo-QueryString -BaseURL $URI -QueryParameters $QueryParameters

        $Response = Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method GET
        if($Response){
            return $Response.result
        }
    }
}
