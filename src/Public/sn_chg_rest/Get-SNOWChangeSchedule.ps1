function Get-SNOWChangeSchedule {
    <#
    .SYNOPSIS
        Finds available time slots for a change request or CI
    .DESCRIPTION
        Starts a lookup of available time slots (based on blackout and maintenance schedules) for a change request, or for a CI and duration.
        This is processed asynchronously, use -Wait to wait for the available slots.
    .OUTPUTS
        PSCustomObject. The worker details, or the worker result with -Wait.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeSchedule
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Get-SNOWChangeSchedule -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -Wait
        Returns the available time slots for the change
    .EXAMPLE
        Get-SNOWChangeSchedule -CI "<ci sys_id>" -DurationSeconds 3600 -PlannedStart (Get-Date).AddDays(1) -Wait
        Returns the available one hour time slots for a CI from tomorrow
    #>
    [CmdletBinding(DefaultParameterSetName='Change')]
    param(
        [Parameter(Mandatory, ParameterSetName='Change', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID,
        [Parameter(Mandatory, ParameterSetName='CI')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a CI
        $CI,
        [Parameter(Mandatory, ParameterSetName='CI')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #The duration of the change in seconds
        $DurationSeconds,
        [Parameter(ParameterSetName='CI')]
        [datetime]
        #The earliest start time to consider (converted to UTC)
        $PlannedStart,
        [Parameter()]
        [switch]
        #Waits for the asynchronous worker to finish and returns its result (see Get-SNOWChangeWorker)
        $Wait
    )
    Process {
        $URI = if($PSCmdlet.ParameterSetName -eq 'Change'){
            "api/sn_chg_rest/change/$Sys_ID/schedule"
        }else{
            ConvertTo-QueryString -BaseURL "api/sn_chg_rest/change/ci/$CI/schedule" -QueryParameters ([ordered]@{
                duration_in_seconds = $DurationSeconds
                planned_start_time  = $(if($PlannedStart){ $PlannedStart.ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss', [System.Globalization.CultureInfo]::InvariantCulture) })
            })
        }

        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            #? Asynchronous endpoints return a worker that can be polled for the result
            if($Wait.IsPresent -and $Response.result.worker.sysId){
                return (Get-SNOWChangeWorker -Sys_ID $Response.result.worker.sysId -Wait)
            }
            return $Response.result
        }
    }
}
