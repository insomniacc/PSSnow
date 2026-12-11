function Get-SNOWSCCatalogItem {
    <#
    .SYNOPSIS
        Retrieves service catalog items, including their variables
    .DESCRIPTION
        Returns a list of catalog items, or the full detail of a specific item (variables, ui policies, pricing etc.), using the Service Catalog API.
        Get-SNOWSCItem can be used to query the sc_cat_item table directly.
    .OUTPUTS
        PSCustomObject. The catalog item/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalogItem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWSCCatalogItem -Text "laptop" -Limit 5
        Returns up to 5 catalog items matching 'laptop'
    .EXAMPLE
        (Get-SNOWSCCatalogItem -Sys_ID "060f3afa3731300054b6a3549dbe5d3e").variables | Select-Object name, label, mandatory
        Returns the variables for a catalog item, useful for building -Properties for New-SNOWSCCartItem or New-SNOWSCOrder
    #>
    [CmdletBinding(DefaultParameterSetName='List')]
    param(
        [Parameter(Mandatory, ParameterSetName='Item', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of a catalog item, returns its full detail including variables
        $Sys_ID,
        [Parameter(ParameterSetName='List')]
        [string]
        #Text to search for in item names and descriptions
        $Text,
        [Parameter(ParameterSetName='List')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a catalog to filter on
        $Catalog,
        [Parameter(ParameterSetName='List')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a category to filter on
        $Category,
        [Parameter(ParameterSetName='List')]
        [ValidateSet('record_producer','order_guide')]
        [string]
        #Item type to filter on (ServiceNow ignores any other value and returns every item type)
        $Type,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of items to return
        $Limit,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of items to skip
        $Offset,
        [Parameter()]
        [ValidateSet("desktop","mobile","both")]
        [string]
        #UI view for which to render the data
        $View
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/items"
    }
    Process {
        $URI = if($Sys_ID){ "$BaseURL/$Sys_ID" }else{ $BaseURL }
        $QueryParameters = @{
            sysparm_text     = $Text
            sysparm_catalog  = $Catalog
            sysparm_category = $Category
            sysparm_type     = $Type
            sysparm_limit    = $(if($Limit){ $Limit })
            sysparm_offset   = $(if($Offset){ $Offset })
            sysparm_view     = $View
        }
        $URI = ConvertTo-QueryString -BaseURL $URI -QueryParameters $QueryParameters

        $Response = Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method GET
        if($Response){
            return $Response.result
        }
    }
}
