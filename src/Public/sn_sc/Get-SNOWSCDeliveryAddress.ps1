function Get-SNOWSCDeliveryAddress {
    <#
    .SYNOPSIS
        Retrieves the delivery address for a user
    .DESCRIPTION
        Returns the shipping address used by the service catalog for the specified user.
    .OUTPUTS
        PSCustomObject. The delivery address.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCDeliveryAddress
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWSCDeliveryAddress
        Returns the delivery address for the user
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','Sys_ID')]
        [string]
        #The sys_id of the user
        $User
    )
    Process {
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_sc/servicecatalog/cart/delivery_address/$User"
        if($Response){
            return $Response.result
        }
    }
}
