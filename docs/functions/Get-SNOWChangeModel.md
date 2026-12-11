---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChangeModel.md
schema: 2.0.0
---

# Get-SNOWChangeModel

## SYNOPSIS
Retrieves change models

## SYNTAX

### List (Default)
```
Get-SNOWChangeModel [-Query <String>] [-TextSearch <String>] [-Order <String>] [-Limit <Int32>]
 [-Offset <Int32>] [-DisplayValue <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Record
```
Get-SNOWChangeModel -Sys_ID <String> [-DisplayValue <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns change models using the Change Management API, or a specific one by sys_id.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWChangeModel -Query "active=true" | Select-Object name, sys_id
Lists the active change models, which can be used with New-SNOWChange -Model
```

## PARAMETERS

### -Sys_ID
The sys_id of a specific record

```yaml
Type: System.String
Parameter Sets: Record
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Query
An encoded query, can be copied directly from the snow web gui

```yaml
Type: System.String
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -TextSearch
Text to search for

```yaml
Type: System.String
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Order
Field to order the results by

```yaml
Type: System.String
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of records to return (ServiceNow default 500)

```yaml
Type: System.Int32
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip

```yaml
Type: System.Int32
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -DisplayValue
Returns field values (false, default), display values (true) or both as objects with value and display_value (all)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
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

PSCustomObject. The record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeModel](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeModel)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

