function Remove-SNOWUserGroupMember {
    <#
    .SYNOPSIS
        Removes a sys_user_grmember record in SNOW
    .DESCRIPTION
        Removes a record from the sys_user_grmember table
    .NOTES
        Uses Remove-SNOWObject as a template function.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWUserGroupMember
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Remove-SNOWUserGroupMember -Sys_ID "<sys_id>"
        Removes a specific record in the table sys_user_grmember
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSShouldProcess", "")]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param ()
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Remove-SNOWObject" }

    Begin {
        $table = "sys_user_grmember"
    }
    Process {
        Invoke-SNOWTableDELETE -table $table -Parameters $PSBoundParameters
    }
}
