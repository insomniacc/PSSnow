---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWUserRoleInheritance.md
schema: 2.0.0
---

# Get-SNOWUserRoleInheritance

## SYNOPSIS
Retrieves a user's granted and inherited roles

## SYNTAX

```
Get-SNOWUserRoleInheritance [-Sys_ID] <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the roles a user has and how they got them: from_role lists roles granted directly or inherited from other roles,
from_group lists roles inherited from group membership.
Requires the user_admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWUserRoleInheritance
Returns the role inheritance of a user
```

### EXAMPLE 2
```powershell
(Get-SNOWUserRoleInheritance -Sys_ID "62826bf03710200044e0bfc8bcbe5df1").from_group
Returns the roles a user inherits from their groups
```

## PARAMETERS

### -Sys_ID
The sys_id of the user

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, user_sysid

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -ProgressAction
Determines how PowerShell responds to progress updates (common parameter).

```yaml
Type: System.Management.Automation.ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

PSCustomObject. user_name, from_role and from_group.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUserRoleInheritance](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUserRoleInheritance)

[https://docs.servicenow.com/csh?topicname=user-role-inheritance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=user-role-inheritance-api.html&version=latest)

