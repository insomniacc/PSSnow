function Set-SNOWChange {
    <#
    .SYNOPSIS
        Updates a change request using the Change Management API
    .DESCRIPTION
        Updates the fields of a change request. State changes are validated against the change model or type.
    .OUTPUTS
        PSCustomObject. The updated change request (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWChange
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Set-SNOWChange -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -Properties @{assignment_group = "Network"} -DisplayValueFields assignment_group
        Sets the assignment group using its display value
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID,
        [Parameter(Mandatory)]
        [hashtable]
        #Field names and values to update
        $Properties,
        [Parameter()]
        [string[]]
        #Fields in -Properties that are set using display values, e.g reference or choice fields by name (sent as encrypted_fields)
        $DisplayValueFields,
        [Parameter()]
        [ValidateSet("true","false","all")]
        [string]
        #Returns field values (false, default), display values (true) or both as objects with value and display_value (all)
        $DisplayValue = "false",
        [Parameter()]
        [switch]
        #Returns the updated change
        $PassThru
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID"
        $Body = @{} + $Properties
        if($DisplayValueFields){
            $Body.encrypted_fields = $DisplayValueFields -join ','
        }
        $Body = $Body | ConvertTo-Json -Depth 10 -Compress

        if($PSCmdlet.ShouldProcess($URI,'PATCH')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return ($Response.result | ConvertFrom-SNOWDisplayValue -DisplayValue $DisplayValue)
            }
        }
    }
}
