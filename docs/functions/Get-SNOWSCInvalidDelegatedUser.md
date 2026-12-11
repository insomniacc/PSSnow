---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCInvalidDelegatedUser.md
schema: 2.0.0
---

# Get-SNOWSCInvalidDelegatedUser

## SYNOPSIS
Checks which users a catalog item cannot be requested for

## SYNTAX

```
Get-SNOWSCInvalidDelegatedUser [-Sys_ID] <String> [-User] <String[]> [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns the users (from the list provided) that the current user cannot request the catalog item on behalf of.
Useful before New-SNOWSCCartItem / New-SNOWSCOrder with -AlsoRequestFor.
An empty result means the item can be requested for all of them.

## EXAMPLES

### EXAMPLE 1
```powershell
","<user sys_id>").invalidUsers
Returns the names of any users the item cannot be ordered for
```

## PARAMETERS

### -Sys_ID
The sys_id of the catalog item

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -User
The sys_ids of the users to check

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
Default value: None
Accept pipeline input: False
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

PSCustomObject. invalidUsers, the names of users the item cannot be requested for.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCInvalidDelegatedUser](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCInvalidDelegatedUser)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

