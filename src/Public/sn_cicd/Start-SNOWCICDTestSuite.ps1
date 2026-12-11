function Start-SNOWCICDTestSuite {
    <#
    .SYNOPSIS
        Runs an automated test suite
    .DESCRIPTION
        Starts an Automated Test Framework (ATF) test suite. Test suites with UI steps need a matching scheduled client test runner (or -RunInCloud).
        Runs asynchronously, use Get-SNOWCICDProgress to track it and Get-SNOWCICDTestSuiteResult for the results.
        Requires the sn_cicd.sys_ci_automation or admin role, and the sn_atf.schedule.enabled property set to true.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details, including a link to the results.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDTestSuite
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Start-SNOWCICDTestSuite -Name "Smoke tests" | Get-SNOWCICDProgress -Wait -TimeoutSeconds 1800 | Get-SNOWCICDTestSuiteResult
        Runs a test suite, waits for it to finish and returns the results
    .EXAMPLE
        Start-SNOWCICDTestSuite -Sys_ID "8fe0d9e61b5e1010e2ad6283cc4bcb11" -Browser chrome -RunInCloud
        Runs a test suite in Chrome using the cloud runner
    #>
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName='Name')]
    param(
        [Parameter(Mandatory, ParameterSetName='Name')]
        [string]
        #The name of the test suite
        $Name,
        [Parameter(Mandatory, ParameterSetName='SysID', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the test suite (sys_atf_test_suite)
        $Sys_ID,
        [Parameter()]
        [ValidateSet('any','chrome','firefox','edge','ie','safari')]
        [string]
        #The browser to run UI steps in, defaults to any
        $Browser,
        [Parameter()]
        [string]
        #The starting browser version, e.g 9 matches 9.x.x.x
        $BrowserVersion,
        [Parameter()]
        [string]
        #The operating system of the client test runner
        $OSName,
        [Parameter()]
        [string]
        #The starting operating system version
        $OSVersion,
        [Parameter()]
        [switch]
        #Runs the suite as a performance test
        $PerformanceRun,
        [Parameter()]
        [switch]
        #Runs the suite with the cloud runner rather than a manual client test runner
        $RunInCloud
    )
    Process {
        $QueryParameters = [ordered]@{
            test_suite_sys_id  = $Sys_ID
            test_suite_name    = $Name
            browser_name       = $(if($Browser){ $Browser.ToLower() })
            browser_version    = $BrowserVersion
            os_name            = $OSName
            os_version         = $OSVersion
            is_performance_run = $(if($PerformanceRun.IsPresent){ $true })
            run_in_cloud       = $(if($RunInCloud.IsPresent){ $true })
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/testsuite/run" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess("$Name$Sys_ID",'Run test suite')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
