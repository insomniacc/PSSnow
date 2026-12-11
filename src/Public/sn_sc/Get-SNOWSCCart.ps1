function Get-SNOWSCCart {
    <#
    .SYNOPSIS
        Gets the current cart
    .DESCRIPTION
        returns the current cart properties
    .EXAMPLE
        Get-SNOWSCCart
        returns the cart object, no parameters required.
    .EXAMPLE
        (Get-SNOWSCCart).items | Select-Object item_name, quantity, cart_item_id
        Lists every item in the cart. ServiceNow groups cart items by recurring frequency (e.g none, yearly), the items property combines them.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCart
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    #>
    [CmdletBinding()]
    param()
    
    $URI = "api/sn_sc/servicecatalog/cart"
    $Response = Invoke-SNOWWebRequest -UseRestMethod -Uri $URI -Method GET
    if($Response){
        return (Add-SNOWSCCartItemProperty -Cart $Response.Result)
    }
}