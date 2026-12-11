function Install-SNOWCICDApp {
    <#
    .SYNOPSIS
        Installs an application from the application repository
    .DESCRIPTION
        Installs the specified application (or application customization) version from the application repository onto the instance.
        The install runs asynchronously, use Get-SNOWCICDProgress to track it. The response includes rollback_version, the version that was previously installed (if any).
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDApp
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.2" | Get-SNOWCICDProgress -Wait
        Installs version 1.0.2 of an application and waits for the install to finish
    .EXAMPLE
        Install-SNOWCICDApp -Sys_ID "90eb8d3a1b1e1010e2ad6283cc4bcbd5" -Version "1.1.0" -AutoUpgradeBaseApp $true
        Installs an application customization, upgrading the base application if required
    #>
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName='Scope')]
    param(
        [Parameter(Mandatory, ParameterSetName='Scope', ValueFromPipelineByPropertyName)]
        [string]
        #The scope name of the application, e.g x_acme_app
        $Scope,
        [Parameter(Mandatory, ParameterSetName='SysID', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the application
        $Sys_ID,
        [Parameter()]
        [string]
        #The version to install, defaults to the latest version
        $Version,
        [Parameter()]
        [string]
        #The base application version to install, do not use when installing an application customization
        $BaseAppVersion,
        [Parameter()]
        [bool]
        #When installing an application customization, upgrades the base application to the recommended version if required
        $AutoUpgradeBaseApp
    )
    Process {
        $QueryParameters = [ordered]@{
            sys_id                = $Sys_ID
            scope                 = $Scope
            version               = $Version
            base_app_version      = $BaseAppVersion
            auto_upgrade_base_app = $(if($PSBoundParameters.ContainsKey('AutoUpgradeBaseApp')){ $AutoUpgradeBaseApp })
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/app_repo/install" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess("$Scope$Sys_ID $Version".Trim(),'Install application')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
