function Invoke-SNOWSCCart {
    <#
    .SYNOPSIS
        Can be used to checkout, submit or empty a cart
    .DESCRIPTION
        Either processes a cart (checkout / submit order) or clears the contents depending on parameters
    .EXAMPLE
        New-SNOWSCCartItem -Sys_ID "e91336da4fff0200086eeed18110c7a3" -Properties @{
            primary_contact  = "a8f98bb0eb32010045e1a5115206fe3a"
            cost_center      = "a581ab703710200044e0bfc8bcbe5de8"
            ip_range         = "127.0.0.1"
            business_purpose = "testing"
        }
        Invoke-SNOWSCCart -Checkout -PassThru
    .EXAMPLE
        New-SNOWSCCartItem -Sys_ID "e91336da4fff0200086eeed18110c7a3" -Properties @{
            primary_contact  = "a8f98bb0eb32010045e1a5115206fe3a"
            cost_center      = "a581ab703710200044e0bfc8bcbe5de8"
            ip_range         = "127.0.0.1"
            business_purpose = "testing"
        }
        Invoke-SNOWSCCart -Empty
    .EXAMPLE
        Invoke-SNOWSCCart -SubmitOrder -PassThru
        Submits the current cart as an order (supports one-step and two-step checkout) and returns the request number
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCCart
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .NOTES
        If one-step checkout, the method checks out (saves) the cart and returns the request number and the request order ID. 
        If two-step checkout, the method returns the cart order status and all the information required for two-step checkout.
    #>
    [CmdletBinding(SupportsShouldProcess,DefaultParameterSetName='checkout')]
    param(
        [Parameter(ParameterSetName='empty')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The cart to empty (defaults to the current user's cart)
        $Sys_id,
        [Parameter(Mandatory, ParameterSetName='empty')]
        [switch]
        #Empties and deletes the cart
        $Empty,
        [Parameter(Mandatory, ParameterSetName='checkout')]
        [switch]
        #Checks out the cart (two-step checkout returns the order status)
        $Checkout,
        [Parameter(Mandatory, ParameterSetName='submit')]
        [switch]
        #Submits the cart as an order, this is supported regardless of the checkout type configured (one-step or two-step)
        $SubmitOrder,
        [Parameter(ParameterSetName='checkout')]
        [Parameter(ParameterSetName='submit')]
        [switch]
        #Returns the request/cart details
        $PassThru
    )
    
    $URI = "api/sn_sc/servicecatalog/cart/"
    $Headers = @{
        'Accept'       = 'application/json'
        'Content-Type' = 'application/json'
    }

    if($Checkout.IsPresent){
        $URI = $URI + "checkout"
        $Method = "POST"
    }

    if($SubmitOrder.IsPresent){
        $URI = $URI + "submit_order"
        $Method = "POST"
    }

    if($Empty){
        if(-not $sys_id){
            $sys_id = (Get-SNOWSCCart).cart_id
        }
        $URI = $URI + "$sys_id/empty"
        $Method = "DELETE"
    }

    if($PSCmdlet.ShouldProcess($URI,$Method)){
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method $Method -Uri $URI -Headers $Headers
        if($Response -and $PassThru.IsPresent){
            return $Response.Result
        }
    }
}