function Get-SNOWChangeWorker {
    <#
    .SYNOPSIS
        Retrieves the status and result of an asynchronous change worker
    .DESCRIPTION
        Some Change Management endpoints (CI association, schedules, impacted services) are processed asynchronously and return a worker.
        This returns the worker state (Waiting, In-Progress, Complete, Error), messages and result. -Wait polls until the worker has finished.
    .OUTPUTS
        PSCustomObject. The worker record.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeWorker
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        (Get-SNOWChangeSchedule -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190").worker | Get-SNOWChangeWorker -Wait
        Waits for the schedule lookup to finish and returns the result
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the worker
        $Sys_ID,
        [Parameter()]
        [switch]
        #Polls until the worker is complete or has failed
        $Wait,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #How long to wait for the worker with -Wait
        $TimeoutSeconds = 300,
        [Parameter()]
        [ValidateRange(1, 60)]
        [int]
        #How often to poll the worker with -Wait
        $PollSeconds = 2
    )
    Process {
        $Timer = [System.Diagnostics.Stopwatch]::StartNew()
        Do{
            $Worker = (Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_chg_rest/change/worker/$Sys_ID").result
            $State = "$($Worker.state.display_value)"
            if(-not $Wait.IsPresent -or $State -in @('Complete','Error') -or -not $Worker){
                break
            }
            if($Timer.Elapsed.TotalSeconds -ge $TimeoutSeconds){
                Write-Error "Timed out after $TimeoutSeconds seconds waiting for change worker $Sys_ID (state: $State)"
                break
            }
            Start-Sleep -Seconds $PollSeconds
        }While($true)

        if($State -eq 'Error'){
            Write-Error "Change worker $Sys_ID failed: $($Worker.messages.errorMessages -join '; ')" -TargetObject $Worker
        }
        return $Worker
    }
}
