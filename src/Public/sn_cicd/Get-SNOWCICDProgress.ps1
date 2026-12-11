function Get-SNOWCICDProgress {
    <#
    .SYNOPSIS
        Retrieves the progress of an asynchronous CI/CD operation
    .DESCRIPTION
        CI/CD operations (application installs, publishes, plugin activations, test suite runs, update set commits etc.) run asynchronously and return a progress id in links.progress.id.
        This returns the progress record. Status is 0 (Pending), 1 (Running), 2 (Successful), 3 (Failed) or 4 (Canceled). -Wait polls until the operation has finished.
        Use -InstanceScan for the progress of instance scans, which use their own result endpoint.
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The progress record, including links to the results.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDProgress
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Get-SNOWCICDProgress -ID "a4fae8911bdc00103d374087bc4bcbbd"
        Returns the current progress of the operation
    .EXAMPLE
        Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.2" | Get-SNOWCICDProgress -Wait
        Installs an application and waits for the installation to finish
    .EXAMPLE
        Start-SNOWCICDInstanceScan -Full | Get-SNOWCICDProgress -InstanceScan -Wait -TimeoutSeconds 3600
        Runs a full instance scan and waits for the result
    #>
    [CmdletBinding(DefaultParameterSetName='ID')]
    param(
        [Parameter(Mandatory, ParameterSetName='ID', ValueFromPipelineByPropertyName)]
        [alias('progress_id')]
        [string]
        #The progress id (links.progress.id) returned by a CI/CD operation
        $ID,
        [Parameter(Mandatory, ParameterSetName='Links', ValueFromPipelineByPropertyName)]
        [PSObject]
        #The links of a CI/CD response, used when piping the response of a CI/CD cmdlet
        $Links,
        [Parameter()]
        [switch]
        #Retrieves the result of an instance scan rather than a general CI/CD operation
        $InstanceScan,
        [Parameter()]
        [switch]
        #Polls until the operation has finished (succeeded, failed or been canceled)
        $Wait,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #How long to wait for the operation with -Wait
        $TimeoutSeconds = 600,
        [Parameter()]
        [ValidateRange(1, 60)]
        [int]
        #How often to poll the operation with -Wait
        $PollSeconds = 5
    )
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Links'){
            $ID = $Links.progress.id
            if(-not $ID){
                Write-Error "The piped object does not contain a progress id (links.progress.id)"
                return
            }
        }

        $URI = if($InstanceScan.IsPresent){ "api/sn_cicd/instance_scan/result/$ID" }else{ "api/sn_cicd/progress/$ID" }
        $Timer = [System.Diagnostics.Stopwatch]::StartNew()
        Do{
            $Progress = (Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI).result
            $Status = "$($Progress.status)"
            if(-not $Wait.IsPresent -or $Status -in @('2','3','4') -or -not $Progress){
                break
            }
            if($Timer.Elapsed.TotalSeconds -ge $TimeoutSeconds){
                Write-Error "Timed out after $TimeoutSeconds seconds waiting for CI/CD operation $ID (status: $($Progress.status_label))"
                break
            }
            Write-Verbose "CI/CD operation $ID is $($Progress.status_label) ($($Progress.percent_complete)%)"
            Start-Sleep -Seconds $PollSeconds
        }While($true)

        if($Status -eq '3'){
            #? The reason is often only in status_detail (e.g "This operation failed" / "Repository authentication failed...")
            $Reason = @($Progress.error, $Progress.status_message, $Progress.status_detail | Where-Object { "$_".Trim() } | ForEach-Object { "$_".Trim() } | Select-Object -Unique) -join ' | '
            Write-Error -Message "CI/CD operation $ID failed: $Reason" -TargetObject $Progress
        }
        return $Progress
    }
}
