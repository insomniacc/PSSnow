function Get-SNOWCICDBatchResult {
    <#
    .SYNOPSIS
        Retrieves the results of a batch install
    .DESCRIPTION
        Returns the batch plan and the state of each package in a batch install, using the results id (links.results.id) from the batch install or progress response.
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The batch_plan and batch_items.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDBatchResult
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        (Get-SNOWCICDBatchResult -ID "a4fae8911bdc00103d374087bc4bcbbd").batch_items | Select-Object name, version, state, status_message
        Returns the state of each package in the batch
    .EXAMPLE
        $Batch | Get-SNOWCICDProgress -Wait | Get-SNOWCICDBatchResult
        Waits for a batch install to finish and returns the results
    #>
    [CmdletBinding(DefaultParameterSetName='ID')]
    param(
        [Parameter(Mandatory, ParameterSetName='ID', ValueFromPipelineByPropertyName)]
        [alias('result_id')]
        [string]
        #The results id (links.results.id) returned by Install-SNOWCICDBatch
        $ID,
        [Parameter(Mandatory, ParameterSetName='Links', ValueFromPipelineByPropertyName)]
        [PSObject]
        #The links of a batch install or progress response, used when piping
        $Links
    )
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Links'){
            $ID = $Links.results.id
            if(-not $ID){
                Write-Error "The piped object does not contain a results id (links.results.id)"
                return
            }
        }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_cicd/app/batch/results/$ID"
        if($Response){
            return $Response.result
        }
    }
}
