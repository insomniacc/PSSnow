function Receive-SNOWCICDUpdateSet {
    <#
    .SYNOPSIS
        Retrieves an update set from a remote instance
    .DESCRIPTION
        Retrieves a completed update set from a source instance into this instance's retrieved update sets, ready to preview and commit.
        Runs asynchronously, use Get-SNOWCICDProgress to track it. Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).
    .OUTPUTS
        PSCustomObject. The CI/CD progress details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Receive-SNOWCICDUpdateSet
    .LINK
        https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest
    .EXAMPLE
        Receive-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae" -SourceSysID "4bc2a2a59d811e10f877036c70ae59c5" -AutoPreview | Get-SNOWCICDProgress -Wait
        Retrieves an update set from the remote instance, previews it and waits for it to finish
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','update_set_id')]
        [string]
        #The sys_id of the update set (sys_update_set) on the source instance
        $Sys_ID,
        [Parameter()]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the remote instance record (sys_update_set_source) to retrieve from
        $SourceSysID,
        [Parameter()]
        [string]
        #The instance id of the remote instance to retrieve from
        $SourceInstanceID,
        [Parameter()]
        [switch]
        #Previews the update set once it has been retrieved
        $AutoPreview,
        [Parameter()]
        [switch]
        #Removes an existing retrieved copy of the update set first
        $CleanupRetrieved
    )
    Process {
        $QueryParameters = [ordered]@{
            update_set_id             = $Sys_ID
            update_source_id          = $SourceSysID
            update_source_instance_id = $SourceInstanceID
            auto_preview              = $(if($AutoPreview.IsPresent){ $true })
            cleanup_retrieved         = $(if($CleanupRetrieved.IsPresent){ $true })
        }
        $URI = ConvertTo-QueryString -BaseURL "api/sn_cicd/update_set/retrieve" -QueryParameters $QueryParameters
        if($PSCmdlet.ShouldProcess($Sys_ID,'Retrieve update set')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI
            if($Response){
                return $Response.result
            }
        }
    }
}
