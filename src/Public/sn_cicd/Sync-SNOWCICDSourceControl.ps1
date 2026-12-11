function Sync-SNOWCICDSourceControl {
    <#
    .SYNOPSIS
        Applies source control changes to an application
    .DESCRIPTION
        Applies the changes from a source control branch to a local application or application customization.
        Unsaved App Engine Studio changes are saved as a stash, which is returned in links.stash by Get-SNOWCICDProgress and can be applied later with -Stash.
        Runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Sync-SNOWCICDSourceControl
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Sync-SNOWCICDSourceControl -Scope "x_acme_app" -Branch "release/1.1" | Get-SNOWCICDProgress -Wait
        Applies the changes from a branch and waits for them to be applied
    .EXAMPLE
        Sync-SNOWCICDSourceControl -Stash "e3b0d3e91b5e1010e2ad6283cc4bcb2a"
        Applies a previously saved stash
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
        [Parameter(ParameterSetName='Scope')]
        [Parameter(ParameterSetName='SysID')]
        [string]
        #The source control branch, defaults to the default branch
        $Branch,
        [Parameter(ParameterSetName='Scope')]
        [Parameter(ParameterSetName='SysID')]
        [bool]
        #For application customizations, upgrades the base application if required (the instance default is true)
        $AutoUpgradeBaseApp,
        [Parameter(Mandatory, ParameterSetName='Stash')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The id of a saved stash (links.stash.id from Get-SNOWCICDProgress) to apply
        $Stash
    )
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Stash'){
            $URI = "api/sn_cicd/sc/apply_stash/$Stash"
        }else{
            $QueryParameters = [ordered]@{
                #? The parameters are app_sys_id/app_scope, sys_id/scope are rejected with "Missing parameter: sys_id or scope required"
                app_sys_id            = $Sys_ID
                app_scope             = $Scope
                branch_name           = $Branch
                auto_upgrade_base_app = $(if($PSBoundParameters.ContainsKey('AutoUpgradeBaseApp')){ $AutoUpgradeBaseApp })
            }
            $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/sc/apply_changes" -QueryParameters $QueryParameters
        }
        if($PSCmdlet.ShouldProcess("$Scope$Sys_ID$Stash",'Apply source control changes')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
