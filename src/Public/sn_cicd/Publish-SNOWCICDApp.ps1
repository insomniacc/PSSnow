function Publish-SNOWCICDApp {
    <#
    .SYNOPSIS
        Publishes an application to the application repository
    .DESCRIPTION
        Publishes the specified application (or application customization) and its artifacts to the application repository, so it can be installed on other instances.
        If no version is specified, the current local version is used, which fails if that version already exists in the repository.
        The publish runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Publish-SNOWCICDApp
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Publish-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3" -DevNotes "Fixes the approval workflow" | Get-SNOWCICDProgress -Wait
        Publishes version 1.0.3 of an application and waits for it to finish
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
        #The version to publish, defaults to the current local version
        $Version,
        [Parameter()]
        [string]
        #Developer notes for the published version
        $DevNotes
    )
    Process {
        $QueryParameters = [ordered]@{
            sys_id    = $Sys_ID
            scope     = $Scope
            version   = $Version
            dev_notes = $DevNotes
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/app_repo/publish" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess("$Scope$Sys_ID $Version".Trim(),'Publish application')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
