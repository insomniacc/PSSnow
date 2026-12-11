function Test-SNOWCICDUpdateSet {
    <#
    .SYNOPSIS
        Previews a retrieved update set
    .DESCRIPTION
        Previews a retrieved update set (sys_remote_update_set) to find any problems or collisions before it is committed.
        Runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Test-SNOWCICDUpdateSet
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest
    .EXAMPLE
        Test-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
        Previews a retrieved update set and waits for the preview to finish
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','remote_update_set_id')]
        [string]
        #The sys_id of the retrieved update set (sys_remote_update_set)
        $Sys_ID
    )
    Process {
        if($PSCmdlet.ShouldProcess($Sys_ID,'Preview update set')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/update_set/preview/$Sys_ID"
            if($Response){
                return $Response.result
            }
        }
    }
}
