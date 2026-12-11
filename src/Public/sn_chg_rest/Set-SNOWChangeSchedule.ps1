function Set-SNOWChangeSchedule {
    <#
    .SYNOPSIS
        Schedules a change request into the first available time slot
    .DESCRIPTION
        Sets the planned start and end dates of a change request to the first available time slot for the given duration.
        This is processed asynchronously, use -Wait to wait for the result.
    .OUTPUTS
        PSCustomObject. The worker details, or the worker result with -Wait.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWChangeSchedule
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Set-SNOWChangeSchedule -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -DurationSeconds 7200 -Wait
        Schedules a two hour change into the first available slot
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
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #The duration of the change in seconds
        $DurationSeconds,
        [Parameter()]
        [datetime]
        #The earliest start time to consider (converted to UTC)
        $PlannedStart,
        [Parameter()]
        [switch]
        #Waits for the asynchronous worker to finish and returns its result (see Get-SNOWChangeWorker)
        $Wait
    )
    Process {
        $URI = "api/sn_chg_rest/change/$Sys_ID/schedule/first_available"
        $Body = @{ duration_in_seconds = $DurationSeconds }
        if($PlannedStart){
            $Body.planned_start_time = $PlannedStart.ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss', [System.Globalization.CultureInfo]::InvariantCulture)
        }
        $Body = $Body | ConvertTo-Json -Compress

        if($PSCmdlet.ShouldProcess($URI,'PATCH')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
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
