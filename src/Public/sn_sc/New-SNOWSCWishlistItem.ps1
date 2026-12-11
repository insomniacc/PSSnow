function New-SNOWSCWishlistItem {
    <#
    .SYNOPSIS
        Adds a catalog item to the wishlist of the current user
    .DESCRIPTION
        Adds a catalog item, with its variables, to the current user's service catalog wishlist.
    .OUTPUTS
        PSCustomObject. The wishlist (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCWishlistItem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        New-SNOWSCWishlistItem -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -Properties @{business_purpose = "Spare"}
        Adds the catalog item to the wishlist
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the catalog item
        $Sys_ID,
        [Parameter()]
        [hashtable]
        #Catalog item variables (name/value pairs)
        $Properties,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Quantity
        $Quantity = 1,
        [Parameter()]
        [switch]
        #Returns the wishlist
        $PassThru
    )
    Begin {
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = "api/sn_sc/servicecatalog/items/$Sys_ID/add_to_wishlist"
        $Body = @{ sysparm_quantity = $Quantity }
        if($Properties){
            $Body.variables = $Properties
        }
        $Body = $Body | ConvertTo-Json -Compress -Depth 10

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
