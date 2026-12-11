function Undo-SNOWCICDUpdateSet {
    <#
    .SYNOPSIS
        Backs out a committed update set
    .DESCRIPTION
        Backs out the changes made by a committed update set. By default any batch installs performed during the commit are also rolled back, use -KeepInstalls to keep them.
        Runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDUpdateSet
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest
    .EXAMPLE
        Undo-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae" -Confirm:$false | Get-SNOWCICDProgress -Wait
        Backs out an update set and waits for the back out to finish
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','update_set_id','local_update_set_id')]
        [string]
        #The sys_id of the committed update set (sys_update_set). The progress of Install-SNOWCICDUpdateSet can be piped in (local_update_set_id)
        $Sys_ID,
        [Parameter()]
        [switch]
        #Keeps any batch installs performed when the update set was committed
        $KeepInstalls
    )
    Process {
        $QueryParameters = [ordered]@{
            update_set_id     = $Sys_ID
            rollback_installs = $(if($KeepInstalls.IsPresent){ $false })
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/update_set/back_out" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess($Sys_ID,'Back out update set')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
