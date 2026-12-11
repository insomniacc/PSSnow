function Get-SNOWUserGroupMember {
    <#
    .SYNOPSIS
        Retrieves a sys_user_grmember record from SNOW
    .DESCRIPTION
        Gets a record from the sys_user_grmember table
    .NOTES
        Uses Get-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUserGroupMember
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Get-SNOWUserGroupMember -group "<group sys_id>"
        Returns all memberships for the specified group
    .EXAMPLE
        Get-SNOWUserGroupMember -limit 1 -verbose
        Returns a single record from sys_user_grmember
    #>

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]
        $group,
        [Parameter()]
        [string]
        $user
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Get-SNOWObject" }

    Begin {
        $table = "sys_user_grmember"
    }
    Process {
        Invoke-SNOWTableREAD -table $table -Parameters $PSBoundParameters
    }
}
