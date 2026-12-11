function Undo-SNOWCICDApp {
    <#
    .SYNOPSIS
        Rolls back an application install
    .DESCRIPTION
        Rolls back an application (or application customization) to the specified version. The version must match the version expected after the rollback,
        e.g the rollback_version returned by Install-SNOWCICDApp. For application customizations this is the base application version.
        The rollback runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDApp
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        $Install = Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3"
        Undo-SNOWCICDApp -Scope "x_acme_app" -Version $Install.rollback_version -Confirm:$false
        Rolls an application back to the version that was installed before
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High', DefaultParameterSetName='Scope')]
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
        [Parameter(Mandatory)]
        [string]
        #The version expected after the rollback
        $Version
    )
    Process {
        $QueryParameters = [ordered]@{
            sys_id  = $Sys_ID
            scope   = $Scope
            version = $Version
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/app_repo/rollback" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess("$Scope$Sys_ID",'Roll back application to version ' + $Version)){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
