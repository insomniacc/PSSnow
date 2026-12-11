function Get-SNOWSCCategory {
    <#
    .SYNOPSIS
        Retrieves service catalog categories
    .DESCRIPTION
        Returns the categories of a catalog, or a specific category, using the Service Catalog API
    .OUTPUTS
        PSCustomObject. The category record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCategory
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWSCCatalog -Text "Service Catalog" | Get-SNOWSCCategory -TopLevelOnly
        Returns the top level categories in the 'Service Catalog' catalog
    .EXAMPLE
        Get-SNOWSCCategory -Category "d258b953c611227a0146101fb1be7c31"
        Returns a specific category
    #>
    [CmdletBinding(DefaultParameterSetName='Catalog')]
    param(
        [Parameter(Mandatory, ParameterSetName='Category')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a category
        $Category,
        [Parameter(Mandatory, ParameterSetName='Catalog', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('sys_id','SysID')]
        [string]
        #The sys_id of the catalog to list categories for
        $Catalog,
        [Parameter(ParameterSetName='Catalog')]
        [switch]
        #Only return top level categories
        $TopLevelOnly,
        [Parameter(ParameterSetName='Catalog')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of categories to return
        $Limit,
        [Parameter(ParameterSetName='Catalog')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of categories to skip
        $Offset,
        [Parameter()]
        [ValidateSet("desktop","mobile","both")]
        [string]
        #UI view for which to render the data
        $View
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog"
    }
    Process {
        $URI = if($PSCmdlet.ParameterSetName -eq 'Category'){
            "$BaseURL/categories/$Category"
        }else{
            "$BaseURL/catalogs/$Catalog/categories"
        }
        $QueryParameters = @{
            sysparm_top_level_only = $(if($TopLevelOnly.IsPresent){ 'true' })
            sysparm_limit          = $(if($Limit){ $Limit })
            sysparm_offset         = $(if($Offset){ $Offset })
            sysparm_view           = $View
        }
        $URI = ConvertTo-QueryString -BaseURL $URI -QueryParameters $QueryParameters

        $Response = Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method GET
        if($Response){
            return $Response.result
        }
    }
}
