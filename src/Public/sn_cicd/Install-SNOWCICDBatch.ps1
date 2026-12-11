function Install-SNOWCICDBatch {
    <#
    .SYNOPSIS
        Installs a batch of applications and plugins
    .DESCRIPTION
        Installs multiple applications and/or plugins in a single batch. Each package needs an id (application sys_id or plugin id) and a type (application or plugin).
        Applications also need a requested_version. Optional package properties are load_demo_data, notes and requested_customization_version.
        The install runs asynchronously, use Get-SNOWCICDProgress to track it, Get-SNOWCICDBatchResult for the results and Undo-SNOWCICDBatch to roll it back.
        Requires the sn_cicd.sys_ci_automation or admin role.
    .OUTPUTS
        PSCustomObject. The CI/CD progress details, including links to the results and rollback.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDBatch
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest
    .EXAMPLE
        $Packages = @(
            @{ id = "90eb8d3a1b1e1010e2ad6283cc4bcbd5"; type = "application"; requested_version = "1.0.2"; load_demo_data = $true }
            @{ id = "com.glide.continuousdelivery"; type = "plugin" }
        )
        $Batch = Install-SNOWCICDBatch -Name "Release 42" -Package $Packages -Notes "Quarterly release"
        $Batch | Get-SNOWCICDProgress -Wait | Get-SNOWCICDBatchResult
        Installs an application and a plugin, waits for the batch to finish and returns the results
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [string]
        #A descriptive name for the batch
        $Name,
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [object[]]
        #The packages to install, as hashtables or objects with id, type and (for applications) requested_version
        $Package,
        [Parameter()]
        [string]
        #Notes for the batch
        $Notes
    )
    Process {
        $Body = [ordered]@{
            name     = $Name
            packages = @($Package)
        }
        if($Notes){
            $Body.notes = $Notes
        }
        if($PSCmdlet.ShouldProcess($Name,"Install batch of $(@($Package).Count) package(s)")){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/app/batch/install" -Body ($Body | ConvertTo-Json -Depth 5 -Compress) -ContentType "application/json;charset=utf-8"
            if($Response){
                return $Response.result
            }
        }
    }
}
