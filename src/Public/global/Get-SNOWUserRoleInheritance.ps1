function Get-SNOWUserRoleInheritance {
    <#
    .SYNOPSIS
        Retrieves a user's granted and inherited roles
    .DESCRIPTION
        Returns the roles a user has and how they got them: from_role lists roles granted directly or inherited from other roles,
        from_group lists roles inherited from group membership. Requires the user_admin role.
    .OUTPUTS
        PSCustomObject. user_name, from_role and from_group.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUserRoleInheritance
    .LINK
        https://docs.servicenow.com/csh?topicname=user-role-inheritance-api.html&version=latest
    .EXAMPLE
        Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWUserRoleInheritance
        Returns the role inheritance of a user
    .EXAMPLE
        (Get-SNOWUserRoleInheritance -Sys_ID "62826bf03710200044e0bfc8bcbe5df1").from_group
        Returns the roles a user inherits from their groups
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','user_sysid')]
        [string]
        #The sys_id of the user
        $Sys_ID
    )
    Process {
        $URI = ConvertTo-QueryString -BaseURL "api/global/user_role_inheritance" -QueryParameters @{ user_sysid = $Sys_ID }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
