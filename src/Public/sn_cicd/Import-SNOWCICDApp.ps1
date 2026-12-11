function Import-SNOWCICDApp {
    <#
    .SYNOPSIS
        Imports an application from source control
    .DESCRIPTION
        Imports an application (or application customization) from a Git repository branch into the instance.
        Requires a credential record (e.g basic_auth_credentials with a Git username and personal access token) that has read and write access to the repository. Runs asynchronously, use Get-SNOWCICDProgress to track it.
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Import-SNOWCICDApp
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        $Credential = (Get-SNOWObject -Table basic_auth_credentials -Query "name=GitHub acme" -Fields sys_id).sys_id
        Import-SNOWCICDApp -RepoUrl "https://github.com/acme/x_acme_app.git" -Branch "main" -CredentialSysID $Credential | Get-SNOWCICDProgress -Wait
        Imports an application from a Git repository and waits for the import to finish
    #>
    [CmdletBinding(SupportsShouldProcess)]
    #? CredentialSysID is the sys_id of a credential record, not a secret
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingPlainTextForPassword', 'CredentialSysID')]
    param(
        [Parameter(Mandatory)]
        [string]
        #The URL of the Git repository
        $RepoUrl,
        [Parameter(Mandatory)]
        [string]
        #The branch to import from
        $Branch,
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the credential record (e.g basic_auth_credentials) for the repository, it needs read and write access
        $CredentialSysID,
        [Parameter()]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the MID server to use for source control operations
        $MidServerSysID,
        [Parameter()]
        [bool]
        #For application customizations, upgrades the base application if required (the instance default is true)
        $AutoUpgradeBaseApp
    )
    Process {
        $QueryParameters = [ordered]@{
            repo_url              = $RepoUrl
            branch_name           = $Branch
            credential_sys_id     = $CredentialSysID
            mid_server_sys_id     = $MidServerSysID
            auto_upgrade_base_app = $(if($PSBoundParameters.ContainsKey('AutoUpgradeBaseApp')){ $AutoUpgradeBaseApp })
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/sc/import" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess("$RepoUrl ($Branch)",'Import application')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
