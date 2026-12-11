function Get-SNOWSCOrderGuideItem {
    <#
    .SYNOPSIS
        Retrieves the catalog items an order guide will order
    .DESCRIPTION
        Submits the order guide variables and returns the catalog items (with their variables) that the order guide rules select.
        The items can then be ordered with Invoke-SNOWSCOrderGuide.
    .OUTPUTS
        PSCustomObject. The catalog items selected by the order guide.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCOrderGuideItem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        $Items = Get-SNOWSCOrderGuideItem -Sys_ID "6690750f4f7b4200086eeed18110c761" -Properties @{ position = "developer" }
        $Items | Select-Object sys_id, name
        Returns the items the 'New employee hire' order guide would order for a developer
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the order guide
        $Sys_ID,
        [Parameter()]
        [hashtable]
        #Order guide variables (name/value pairs)
        $Properties
    )
    Begin {
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = "api/sn_sc/servicecatalog/items/$Sys_ID/submit_guide"
        $Body = @{ variables = $(if($Properties){ $Properties }else{ @{} }) } | ConvertTo-Json -Compress -Depth 10
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PUT -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
        if($Response){
            return $Response.result
        }
    }
}
