function New-SNOWUserGroupMember {
    <#
    .SYNOPSIS
        Creates a sys_user_grmember record in SNOW
    .DESCRIPTION
        Creates a record in the sys_user_grmember table
    .NOTES
        Uses New-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWUserGroupMember
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        New-SNOWUserGroupMember -Properties @{"<key>"="<value>"} -PassThru
        Creates a single record in sys_user_grmember and returns the new record with SysID
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [string]
        $group,
        [Parameter()]
        [string]
        $user
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "New-SNOWObject" }

    Begin {
        $table = "sys_user_grmember"
    }
    Process {
        Invoke-SNOWTableCREATE -table $table -Parameters $PSBoundParameters
    }
}
