function New-SNOWSCOrder {
    <#
    .SYNOPSIS
        Orders a service catalog item
    .DESCRIPTION
        Orders a catalog item directly (order now), bypassing the cart. Returns the request number and sys_id with -PassThru.
    .OUTPUTS
        PSCustomObject. The created request (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCOrder
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        New-SNOWSCOrder -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -Properties @{business_purpose="New starter"} -PassThru
        Orders a single catalog item and returns the request details
    .NOTES
        While using this function it is possible to bypass any validation that may be present on the web form.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        # The sys_id for the catalog item
        $Sys_ID,
        [Parameter()]
        [hashtable]
        # Catalog item variables (name/value pairs)
        $Properties,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Quantity to order
        $Quantity = 1,
        [Parameter()]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the user the item is requested for
        $RequestedFor,
        [Parameter()]
        [ValidateCount(0,50)]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript }})]
        [array]
        #An array of sys_id's to order the item for. If the associated item does not have the requested_for variable set, the request is rejected.
        $AlsoRequestFor,
        [Parameter()]
        [switch]
        #Returns the request details
        $PassThru
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/items"
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = "$BaseURL/$Sys_ID/order_now"
        $Body = @{
            variables        = $Properties
            sysparm_quantity = $Quantity
        }
        if($RequestedFor){
            $Body.sysparm_requested_for = $RequestedFor
        }
        if($AlsoRequestFor){
            $Body.sysparm_also_request_for = $AlsoRequestFor -join ","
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
