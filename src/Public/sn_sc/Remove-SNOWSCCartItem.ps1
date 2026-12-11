function Remove-SNOWSCCartItem {
    <#
    .SYNOPSIS
        Removes an item from the cart of the current user
    .DESCRIPTION
        Deletes a single item from the service catalog cart. Use Invoke-SNOWSCCart -Empty to remove everything.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWSCCartItem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        (Get-SNOWSCCart).items | Where-Object {$_.item_name -eq "Standard Laptop"} | Remove-SNOWSCCartItem
        Removes the 'Standard Laptop' item from the cart
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        # The cart_item_id of the item in the cart (see Get-SNOWSCCart)
        $Cart_Item_ID
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/cart"
    }
    Process {
        $URI = "$BaseURL/$Cart_Item_ID"
        if($PSCmdlet.ShouldProcess($URI,'DELETE')){
            [void](Invoke-SNOWWebRequest -UseRestMethod -Method DELETE -URI $URI)
        }
    }
}
