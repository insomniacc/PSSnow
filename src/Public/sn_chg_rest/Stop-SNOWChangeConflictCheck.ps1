function Stop-SNOWChangeConflictCheck {
    <#
    .SYNOPSIS
        Cancels a running conflict check
    .DESCRIPTION
        Cancels the running conflict checking process for a change request.
    .OUTPUTS
        None.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Stop-SNOWChangeConflictCheck
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Stop-SNOWChangeConflictCheck -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190"
        Cancels the conflict check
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
        $URI = "api/sn_chg_rest/change/$Sys_ID/conflict"
        if($PSCmdlet.ShouldProcess($URI,'DELETE')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method DELETE -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
