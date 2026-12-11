function Undo-SNOWCICDPlugin {
    <#
    .SYNOPSIS
        Rolls back a plugin
    .DESCRIPTION
        Rolls back the specified plugin to the previously installed version. Returns an error if there is no previous version.
        The rollback runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDPlugin
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Undo-SNOWCICDPlugin -ID "com.servicenow_now_calendar" -Confirm:$false | Get-SNOWCICDProgress -Wait
        Rolls back a plugin and waits for the rollback to finish
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [alias('plugin_id')]
        [string]
        #The id of the plugin
        $ID
    )
    Process {
        if($PSCmdlet.ShouldProcess($ID,'Roll back plugin')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/plugin/$([System.Uri]::EscapeDataString($ID))/rollback"
            if($Response){
                return $Response.result
            }
        }
    }
}
