function Start-SNOWCICDInstanceScan {
    <#
    .SYNOPSIS
        Starts an instance scan
    .DESCRIPTION
        Runs Instance Scan checks against the instance. Supported scans are:
        a full scan of all active checks (-Full), a point scan of a single record (-Table and -Sys_ID),
        a suite scan against scoped applications (-Suite and -ScopedApp) or update sets (-Suite and -UpdateSet), and a re-run of a previous suite scan (-Combo).
        Scans run asynchronously, use Get-SNOWCICDProgress -InstanceScan to track them. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDInstanceScan
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Start-SNOWCICDInstanceScan -Full | Get-SNOWCICDProgress -InstanceScan -Wait -TimeoutSeconds 3600
        Runs a full instance scan and waits for the result
    .EXAMPLE
        Get-SNOWIncident -number "INC0010001" | Start-SNOWCICDInstanceScan -Table incident
        Runs a point scan against an incident
    .EXAMPLE
        Start-SNOWCICDInstanceScan -Suite "0f5e3c7d1b6e0010e2ad6283cc4bcb71" -ScopedApp "90eb8d3a1b1e1010e2ad6283cc4bcbd5"
        Runs a suite of checks against a scoped application
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ParameterSetName='Full')]
        [switch]
        #Runs all active checks against the instance
        $Full,
        [Parameter(Mandatory, ParameterSetName='Point', ValueFromPipelineByPropertyName)]
        [alias('sys_class_name')]
        [string]
        #The table of the record to scan, e.g incident
        $Table,
        [Parameter(Mandatory, ParameterSetName='Point', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the record to scan
        $Sys_ID,
        [Parameter(Mandatory, ParameterSetName='ScopedApp')]
        [Parameter(Mandatory, ParameterSetName='UpdateSet')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the check suite (scan_check_suite)
        $Suite,
        [Parameter(Mandatory, ParameterSetName='ScopedApp')]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [string[]]
        #The sys_ids of the scoped applications (sys_scope) to scan
        $ScopedApp,
        [Parameter(Mandatory, ParameterSetName='UpdateSet')]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [string[]]
        #The sys_ids of the update sets (sys_update_set) to scan
        $UpdateSet,
        [Parameter(Mandatory, ParameterSetName='Combo')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a previous suite scan (scan_combo) to run again
        $Combo
    )
    Process {
        $Body = $null
        $URI = switch($PSCmdlet.ParameterSetName){
            'Full'      { if(-not $Full.IsPresent){ return }; "api/sn_cicd/instance_scan/full_scan" }
            'Point'     { ConvertTo-QueryString -BaseURL "api/sn_cicd/instance_scan/point_scan" -QueryParameters ([ordered]@{ target_table = $Table; target_sys_id = $Sys_ID }) }
            'ScopedApp' { "api/sn_cicd/instance_scan/suite_scan/$Suite/scoped_apps"; $Body = @{ app_scope_sys_ids = @($ScopedApp) } }
            'UpdateSet' { "api/sn_cicd/instance_scan/suite_scan/$Suite/update_sets"; $Body = @{ update_set_sys_ids = @($UpdateSet) } }
            'Combo'     { "api/sn_cicd/instance_scan/suite_scan/combo/$Combo" }
        }

        $Parameters = @{
            UseRestMethod = $true
            Method        = 'POST'
            URI           = $URI
        }
        if($Body){
            $Parameters.Body = $Body | ConvertTo-Json -Compress
            $Parameters.ContentType = "application/json;charset=utf-8"
        }
        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest @Parameters
            if($Response){
                return $Response.result
            }
        }
    }
}
