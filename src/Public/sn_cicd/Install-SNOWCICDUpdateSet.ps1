function Install-SNOWCICDUpdateSet {
    <#
    .SYNOPSIS
        Commits retrieved update sets
    .DESCRIPTION
        Commits one or more retrieved update sets (sys_remote_update_set). Multiple update sets are committed in a single operation, in the order given.
        Update sets must be previewed first unless -Force is used. -Force also allows update sets to be committed out of order or again.
        Runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDUpdateSet
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest
    .EXAMPLE
        Install-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
        Commits a previewed update set and waits for the commit to finish
    .EXAMPLE
        Install-SNOWCICDUpdateSet -Sys_ID "0a9f45ab9d415e10f877036c70ae5968","c2e89999c9e19e10f877184664aecd40" -Force
        Commits two update sets in order, without requiring a preview
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [alias('SysID','remote_update_set_id')]
        [string[]]
        #The sys_ids of the retrieved update sets (sys_remote_update_set) to commit, in commit order
        $Sys_ID,
        [Parameter()]
        [switch]
        #Commits without a preview, out of order or again
        $Force
    )
    Process {
        $URI = if(@($Sys_ID).Count -eq 1){
            "api/sn_cicd/update_set/commit/$Sys_ID"
        }else{
            ConvertTo-QueryString -BaseURL "api/sn_cicd/update_set/commitMultiple" -QueryParameters @{ remote_update_set_ids = $Sys_ID -join ',' }
        }
        $Body = @{ force_commit = $Force.IsPresent.ToString().ToLower() } | ConvertTo-Json -Compress
        if($PSCmdlet.ShouldProcess(($Sys_ID -join ', '),'Commit update set')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response){
                return $Response.result
            }
        }
    }
}
