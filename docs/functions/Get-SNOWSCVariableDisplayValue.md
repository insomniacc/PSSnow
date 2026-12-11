---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCVariableDisplayValue.md
schema: 2.0.0
---

# Get-SNOWSCVariableDisplayValue

## SYNOPSIS
Retrieves the display value of a catalog variable

## SYNTAX

```
Get-SNOWSCVariableDisplayValue [-Sys_ID] <String> [-Value] <String> [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns the display value for a value of a catalog variable, e.g the name of the user a reference variable points to.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCVariableDisplayValue -Sys_ID "2a3947a10a0a020e007f12648f8790c0" -Value "62826bf03710200044e0bfc8bcbe5df1"
Returns the display value of a user reference variable, e.g "Abel Tuter (Architect)"
```

## PARAMETERS

### -Sys_ID
The sys_id of the variable (item_option_new)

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

### -Value
The value to get the display value for, e.g the sys_id of the referenced record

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

String.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCVariableDisplayValue](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCVariableDisplayValue)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

