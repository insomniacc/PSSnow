function Get-SNOWSCWishlist {
    <#
    .SYNOPSIS
        Retrieves the wishlist of the current user
    .DESCRIPTION
        Returns the items in the current user's service catalog wishlist, or a specific wishlist item.
    .OUTPUTS
        PSCustomObject. The wishlist or wishlist item.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCWishlist
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWSCWishlist
        Returns the current user's wishlist
    #>
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The cart_item_id of a specific wishlist item
        $Cart_Item_ID
    )
    Process {
        $URI = "api/sn_sc/servicecatalog/wishlist"
        if($Cart_Item_ID){
            $URI = "$URI/$Cart_Item_ID"
        }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
