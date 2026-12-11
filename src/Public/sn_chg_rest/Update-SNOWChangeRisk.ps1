function Update-SNOWChangeRisk {
    <#
    .SYNOPSIS
        Recalculates the risk and impact of a change
    .DESCRIPTION
        Recalculates the risk and impact of a change request (any change type).
    .OUTPUTS
        PSCustomObject. The risk calculation result.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Update-SNOWChangeRisk
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Update-SNOWChangeRisk -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190"
        Recalculates the risk of the change
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID/risk"
        if($PSCmdlet.ShouldProcess($URI,'PATCH')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
