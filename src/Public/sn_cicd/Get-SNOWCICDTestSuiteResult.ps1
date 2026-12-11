function Get-SNOWCICDTestSuiteResult {
    <#
    .SYNOPSIS
        Retrieves the results of an automated test suite run
    .DESCRIPTION
        Returns the results of a test suite run (status, duration and success, failure, skip and error counts, including child suites),
        using the results id (links.results.id) from Start-SNOWCICDTestSuite or Get-SNOWCICDProgress.
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The test suite results.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDTestSuiteResult
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Get-SNOWCICDTestSuiteResult -ID "2891389d1b1040103d374087bc4bcb09"
        Returns the results of a test suite run
    .EXAMPLE
        $Results = Start-SNOWCICDTestSuite -Name "Smoke tests" | Get-SNOWCICDProgress -Wait | Get-SNOWCICDTestSuiteResult
        if($Results.rolledup_test_failure_count -gt 0){ throw "$($Results.rolledup_test_failure_count) tests failed" }
        Fails a pipeline when any tests fail
    #>
    [CmdletBinding(DefaultParameterSetName='ID')]
    param(
        [Parameter(Mandatory, ParameterSetName='ID', ValueFromPipelineByPropertyName)]
        [alias('result_id')]
        [string]
        #The results id (links.results.id) of the test suite run
        $ID,
        [Parameter(Mandatory, ParameterSetName='Links', ValueFromPipelineByPropertyName)]
        [PSObject]
        #The links of a test suite run or progress response, used when piping
        $Links
    )
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Links'){
            $ID = $Links.results.id
            if(-not $ID){
                Write-Error "The piped object does not contain a results id (links.results.id)"
                return
            }
        }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_cicd/testsuite/results/$ID"
        if($Response){
            return $Response.result
        }
    }
}
