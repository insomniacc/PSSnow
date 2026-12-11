function Add-SNOWChangeCI {
    <#
    .SYNOPSIS
        Associates CIs with a change request
    .DESCRIPTION
        Associates CIs with a change request as affected CIs, impacted services or service offerings. This is processed asynchronously, use -Wait to wait for the result.
    .OUTPUTS
        PSCustomObject. The worker details, or the worker result with -Wait.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Add-SNOWChangeCI
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Add-SNOWChangeCI -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -AssociationType Affected -CI "<ci sys_id>","<ci sys_id>" -RefreshImpactedServices -Wait
        Adds two affected CIs, refreshes the impacted services and waits for the result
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
        [ValidateSet('Affected','Impacted','Offering')]
        [string]
        #The type of association: affected CIs, impacted services or service offerings
        $AssociationType,
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [string[]]
        #The sys_ids of the CIs to associate
        $CI,
        [Parameter()]
        [switch]
        #Refreshes the impacted services based on the primary CI (affected CIs only)
        $RefreshImpactedServices,
        [Parameter()]
        [switch]
        #Waits for the asynchronous worker to finish and returns its result (see Get-SNOWChangeWorker)
        $Wait
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID/ci"
        $Body = @{
            association_type          = $AssociationType.ToLower()
            cmdb_ci_sys_ids           = $CI -join ','
            refresh_impacted_services = $RefreshImpactedServices.IsPresent
        } | ConvertTo-Json -Compress

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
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
