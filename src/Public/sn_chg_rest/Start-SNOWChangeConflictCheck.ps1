function Start-SNOWChangeConflictCheck {
    <#
    .SYNOPSIS
        Starts conflict checking for a change request
    .DESCRIPTION
        Starts a conflict check (e.g blackout or maintenance schedules, other changes on the same CIs). Use Get-SNOWChangeConflict for the results.
    .OUTPUTS
        PSCustomObject. The conflict checking process details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Start-SNOWChangeConflictCheck
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Start-SNOWChangeConflictCheck -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190"
        Starts a conflict check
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
        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
