---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Test-SNOWSCItemDelegation.md
schema: 2.0.0
---

# Test-SNOWSCItemDelegation

## SYNOPSIS
Checks whether a catalog item can be requested for a user

## SYNTAX

```
Test-SNOWSCItemDelegation [-Sys_ID] <String> [-User] <String> [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns $true if the specified user has the rights to acquire the catalog item (so it can be requested on their behalf), otherwise $false.
Use Get-SNOWSCInvalidDelegatedUser to check several users at once.

## EXAMPLES

### EXAMPLE 1
```powershell
Test-SNOWSCItemDelegation -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -User "62826bf03710200044e0bfc8bcbe5df1"
Returns $true if the item can be requested for the user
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
The sys_id of the user

```yaml
Type: System.String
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

Boolean.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Test-SNOWSCItemDelegation](https://github.com/insomniacc/PSSnow/wiki/Test-SNOWSCItemDelegation)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

