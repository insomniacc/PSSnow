function Enable-SNOWCICDPlugin {
    <#
    .SYNOPSIS
        Activates a plugin
    .DESCRIPTION
        Activates the specified plugin, e.g com.glide.continuousdelivery. The plugin id is shown as ID on the plugin card on the Plugins page.
        Activation runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Enable-SNOWCICDPlugin
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        Enable-SNOWCICDPlugin -ID "com.servicenow_now_calendar" | Get-SNOWCICDProgress -Wait
        Activates a plugin and waits for the activation to finish
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [alias('plugin_id')]
        [string]
        #The id of the plugin
        $ID
    )
    Process {
        if($PSCmdlet.ShouldProcess($ID,'Activate plugin')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/plugin/$([System.Uri]::EscapeDataString($ID))/activate"
            if($Response){
                return $Response.result
            }
        }
    }
}
