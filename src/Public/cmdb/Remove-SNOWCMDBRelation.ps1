function Remove-SNOWCMDBRelation {
    <#
    .SYNOPSIS
        Removes a relation from a CMDB configuration item
    .DESCRIPTION
        Deletes a relation (cmdb_rel_ci) from a CI using the CMDB Instance API
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWCMDBRelation
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest
    .EXAMPLE
        Remove-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Relation_Sys_ID "<cmdb_rel_ci sys_id>"
        Removes the relation from the specified CI after confirmation
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The CMDB class, e.g cmdb_ci_linux_server
        $ClassName,
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the CI
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the relation (cmdb_rel_ci) to remove
        $Relation_Sys_ID
    )
    Begin {
        $BaseURL = "api/now/cmdb/instance"
    }
    Process {
        $URI = "$BaseURL/$ClassName/$Sys_ID/relation/$Relation_Sys_ID"
        if($PSCmdlet.ShouldProcess($URI,'DELETE')){
            [void](Invoke-SNOWWebRequest -UseRestMethod -Method DELETE -URI $URI)
        }
    }
}
