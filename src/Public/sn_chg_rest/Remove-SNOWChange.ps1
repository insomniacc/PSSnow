function Remove-SNOWChange {
    <#
    .SYNOPSIS
        Deletes a change request using the Change Management API
    .DESCRIPTION
        Deletes a change request. Requires the change_manager or admin role.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWChange
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Remove-SNOWChange -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190"
        Deletes the change request after confirmation
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID"
        if($PSCmdlet.ShouldProcess($URI,'DELETE')){
            [void](Invoke-SNOWWebRequest -UseRestMethod -Method DELETE -URI $URI)
        }
    }
}
