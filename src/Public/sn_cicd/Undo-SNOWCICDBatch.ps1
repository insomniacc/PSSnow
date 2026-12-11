function Undo-SNOWCICDBatch {
    <#
    .SYNOPSIS
        Rolls back a batch install
    .DESCRIPTION
        Rolls back all the packages installed by Install-SNOWCICDBatch, using the rollback id (links.rollback.id) from the batch install response.
        The rollback runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDBatch
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        $Batch | Undo-SNOWCICDBatch -Confirm:$false | Get-SNOWCICDProgress -Wait
        Rolls back a batch install and waits for the rollback to finish
    .EXAMPLE
        Undo-SNOWCICDBatch -ID "a4fae8911bdc00103d374087bc4bcbbd"
        Rolls back a batch install by rollback id
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High', DefaultParameterSetName='ID')]
    param(
        [Parameter(Mandatory, ParameterSetName='ID', ValueFromPipelineByPropertyName)]
        [alias('rollback_id')]
        [string]
        #The rollback id (links.rollback.id) returned by Install-SNOWCICDBatch
        $ID,
        [Parameter(Mandatory, ParameterSetName='Links', ValueFromPipelineByPropertyName)]
        [PSObject]
        #The links of a batch install response, used when piping the response of Install-SNOWCICDBatch
        $Links
    )
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Links'){
            $ID = $Links.rollback.id
            if(-not $ID){
                Write-Error "The piped object does not contain a rollback id (links.rollback.id)"
                return
            }
        }
        if($PSCmdlet.ShouldProcess($ID,'Roll back batch install')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/app/batch/rollback/$ID"
            if($Response){
                return $Response.result
            }
        }
    }
}
