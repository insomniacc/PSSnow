function Get-SNOWChangeConflict {
    <#
    .SYNOPSIS
        Retrieves the conflict check results for a change request
    .DESCRIPTION
        Returns the status and results of the most recent conflict check for a change request.
    .OUTPUTS
        PSCustomObject. status, last_run, job_status and conflicts.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeConflict
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        (Get-SNOWChangeConflict -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190").conflicts
        Returns the conflicts found by the last conflict check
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
        $URI = "api/sn_chg_rest/change/$Sys_ID/conflict"
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
