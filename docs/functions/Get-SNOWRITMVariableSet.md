---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWRITMVariableSet.md
schema: 2.0.0
---

# Get-SNOWRITMVariableSet

## SYNOPSIS
Gets all associated variables for a RITM

## SYNTAX

### sys_id (Default)
```
Get-SNOWRITMVariableSet -Sys_Id <String> [-IncludeLabels] [-IncludeMultiRow]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### number
```
Get-SNOWRITMVariableSet -Number <String> [-IncludeLabels] [-IncludeMultiRow]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns all the RITM variables and display labels

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWRITMVariableSet -number "RITM0010001"
Returns RITM Variables for RITM0010001
```

### EXAMPLE 2
```powershell
Get-SNOWRITMVariableSet -Sys_id a07e6bd947616110d3e5fa8bd36d4339
Returns RITM Variables for the RITM with a sys_id of a07e6bd947616110d3e5fa8bd36d4339
```

### EXAMPLE 3
```powershell
Get-SNOWRITMVariableSet -number "RITM0010001" -IncludeLabels
Returns RITM Variables for RITM0010001, adding the display label to the output object
```

### EXAMPLE 4
```powershell
Get-SNOWSCRequestedItem -Number "RITM0010001" | Get-SNOWRITMVariableSet
Returns RITM Variables for RITM0010001
```

### EXAMPLE 5
```powershell
(Get-SNOWRITMVariableSet -number "RITM0010001" -IncludeMultiRow).server_list | Format-Table
Returns the rows of the multi-row variable set 'server_list' (one object per row)
```

## PARAMETERS

### -Number
The RITM number, e.g RITM0010001

```yaml
Type: System.String
Parameter Sets: number
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_Id
The sys_id of the RITM

```yaml
Type: System.String
Parameter Sets: sys_id
Aliases: sysid

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -IncludeLabels
Each variable is returned as an object with a label and value

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -IncludeMultiRow
Includes multi-row variable sets, each is returned as an array of row objects (requires an additional call)

```yaml
Type: System.Management.Automation.SwitchParameter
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

## NOTES
Variable names are not unique across variable sets, if a name is repeated the duplicates are suffixed (e.g name_2).

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWRITMVariableSet](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWRITMVariableSet)

