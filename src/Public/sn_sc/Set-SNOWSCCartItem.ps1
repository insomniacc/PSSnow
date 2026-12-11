function Set-SNOWSCCartItem {
    <#
    .SYNOPSIS
        Updates an item in the cart of the current user
    .DESCRIPTION
        Updates the quantity and/or variables of an item already in the service catalog cart
    .OUTPUTS
        PSCustomObject. The updated cart (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWSCCartItem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        (Get-SNOWSCCart).items | Select-Object -First 1 | Set-SNOWSCCartItem -Quantity 2 -PassThru
        Sets the quantity of the first item in the cart to 2
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        # The cart_item_id of the item in the cart (see Get-SNOWSCCart)
        $Cart_Item_ID,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #The new quantity
        $Quantity,
        [Parameter()]
        [hashtable]
        # Catalog item variables (name/value pairs), required if the item has mandatory variables
        $Properties,
        [Parameter()]
        [switch]
        #Returns the updated cart
        $PassThru
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/cart"
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = "$BaseURL/$Cart_Item_ID"
        $Body = @{ sysparm_quantity = $Quantity }
        if($Properties){
            $Body.variables = $Properties
        }
        $Body = $Body | ConvertTo-Json -Compress -Depth 10

        if($PSCmdlet.ShouldProcess($URI,'PUT')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PUT -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
