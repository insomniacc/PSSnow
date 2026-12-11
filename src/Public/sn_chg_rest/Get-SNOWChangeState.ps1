function Get-SNOWChangeState {
    <#
    .SYNOPSIS
        Retrieves the states a change request can move to
    .DESCRIPTION
        Returns the available states (including the current state) for a change request, with the transition details and the conditions that must be met.
    .OUTPUTS
        PSCustomObject. available_states, state_transitions and state_label.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeState
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        (Get-SNOWChangeState -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190").available_states
        Returns the state values the change can move to
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID
    )
    Process {
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_chg_rest/change/$Sys_ID/nextstates"
        if($Response){
            return $Response.result
        }
    }
}
