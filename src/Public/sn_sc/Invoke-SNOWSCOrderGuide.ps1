function Invoke-SNOWSCOrderGuide {
    <#
    .SYNOPSIS
        Adds the items of an order guide to the cart
    .DESCRIPTION
        Checks out an order guide: the items it selected are added to the cart, use Invoke-SNOWSCCart -SubmitOrder to create the request.
        Call Get-SNOWSCOrderGuideItem first (it records the order guide's selection in the cart), and send every item it returned, with any mandatory variables filled in.
        Otherwise ServiceNow returns "All required items not sent" or "Mandatory variables are required".
    .OUTPUTS
        PSCustomObject. The cart (-PassThru only). As with Get-SNOWSCCart, the items property combines the items of every recurring frequency group.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCOrderGuide
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        $Guide = "6690750f4f7b4200086eeed18110c761"
        $GuideItems = Get-SNOWSCOrderGuideItem -Sys_ID $Guide -Properties @{ hiring_manager = "62826bf03710200044e0bfc8bcbe5df1"; remote = "false"; standard_package = "true" }
        $GuideItems | Select-Object name, @{ n = 'mandatory'; e = { ($_.variables | Where-Object mandatory).name } }
        Lists the items the order guide selects, and the mandatory variables of each
    .EXAMPLE
        $Items = $GuideItems | ForEach-Object {
            $Variables = @{}
            if($_.name -eq "New Email Account"){ $Variables.new_email = "bruce.wayne@example.com" }
            @{ sys_id = $_.sys_id; sysparm_quantity = 1; variables = $Variables }
        }
        Invoke-SNOWSCOrderGuide -Sys_ID $Guide -Items $Items
        Invoke-SNOWSCCart -SubmitOrder -PassThru
        Adds every item the order guide selected to the cart, with the mandatory variable filled in, then submits the order and returns the request number
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the order guide
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateCount(1, [int]::MaxValue)]
        [hashtable[]]
        #The items to order, each with a sys_id and optionally sysparm_quantity (default 1) and variables
        $Items,
        [Parameter()]
        [switch]
        #Returns the request details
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
        $URI = "api/sn_sc/servicecatalog/items/$Sys_ID/checkout_guide"
        $Body = @{ items = $Items } | ConvertTo-Json -Compress -Depth 10

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
            if($Response -and $PassThru.IsPresent){
                return (Add-SNOWSCCartItemProperty -Cart $Response.result)
            }
        }
    }
}
