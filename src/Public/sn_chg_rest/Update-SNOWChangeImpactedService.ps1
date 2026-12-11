function Update-SNOWChangeImpactedService {
    <#
    .SYNOPSIS
        Refreshes the impacted services of a change request
    .DESCRIPTION
        Refreshes the impacted services of a change request based on its primary CI. This is processed asynchronously, use -Wait to wait for the result.
    .OUTPUTS
        PSCustomObject. The worker details, or the worker result with -Wait.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Update-SNOWChangeImpactedService
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Update-SNOWChangeImpactedService -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -Wait
        Refreshes the impacted services and waits for the result
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID,
        [Parameter()]
        [switch]
        #Waits for the asynchronous worker to finish and returns its result (see Get-SNOWChangeWorker)
        $Wait
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID/refresh_impacted_services"
        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                #? Asynchronous endpoints return a worker that can be polled for the result
                if($Wait.IsPresent -and $Response.result.worker.sysId){
                    return (Get-SNOWChangeWorker -Sys_ID $Response.result.worker.sysId -Wait)
                }
                return $Response.result
            }
        }
    }
}
