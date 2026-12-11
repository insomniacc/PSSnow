function New-SNOWCICDUpdateSet {
    <#
    .SYNOPSIS
        Creates an update set
    .DESCRIPTION
        Creates a new update set in the specified application scope. Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).
    .OUTPUTS
        PSCustomObject. The status details and update_set_id, the sys_id of the new update set.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWCICDUpdateSet
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest
    .EXAMPLE
        (New-SNOWCICDUpdateSet -Name "CHG0040007 - Approval changes" -Scope "global" -Description "Approval workflow changes").update_set_id
        Creates an update set in the global scope and returns its sys_id
    #>
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName='Scope')]
    param(
        [Parameter(Mandatory)]
        [string]
        #The name of the update set
        $Name,
        [Parameter(Mandatory, ParameterSetName='Scope')]
        [string]
        #The scope name of the application, e.g global or x_acme_app
        $Scope,
        [Parameter(Mandatory, ParameterSetName='SysID')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the application (sys_scope)
        $Sys_ID,
        [Parameter()]
        [string]
        #The description of the update set
        $Description
    )
    Process {
        $QueryParameters = [ordered]@{
            update_set_name = $Name
            sys_id          = $Sys_ID
            scope           = $Scope
            description     = $Description
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/update_set/create" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess($Name,'Create update set')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
