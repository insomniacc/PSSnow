---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWRITMVariable.md
schema: 2.0.0
---

# Set-SNOWRITMVariable

## SYNOPSIS
Set the value of a variable associated with a RITM

## SYNTAX

### sys_id (Default)
```
Set-SNOWRITMVariable -Sys_Id <String> -Name <String> -Value <Object> [-ProgressAction <ActionPreference>]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

### number
```
Set-SNOWRITMVariable -Number <String> -Name <String> -Value <Object> [-ProgressAction <ActionPreference>]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Updates the value of a variable in the sc_item_option table.
A multi-row variable set is updated by its name (the variable set's internal name), -Value then takes all of its rows and replaces the existing rows in the sc_multi_row_question_answer table.
The columns of a multi-row variable set cannot be set on their own, set the whole variable set instead.

## EXAMPLES

### EXAMPLE 1
```powershell
Set-SNOWRITMVariable -Sys_id "a07e6bd947616110d3e5fa8bd36d4339" -Name "business_purpose" -Value "Hello World"
Sets the value of business_purpose on a RITM with the sys_id of 'a07e6bd947616110d3e5fa8bd36d4339' to 'Hello World'
```

### EXAMPLE 2
```powershell
Set-SNOWRITMVariable -Number "RITM0010001" -Name "business_purpose" -Value "Hello World"
Sets the value of business_purpose on RITM00100001 to 'Hello World'
```

### EXAMPLE 3
```powershell
Get-SNOWSCRequestedItem -number "RITM00100001" | Set-SNOWRITMVariable -Name "business_purpose" -Value "Hello World"
Sets the value of business_purpose on RITM00100001 to 'Hello World'
```

### EXAMPLE 4
```powershell
$Rows = @(
    @{ device_type = "iphone"; storage = "256"; quantity = "2" }
    @{ device_type = "android"; storage = "64"; quantity = "1" }
)
Set-SNOWRITMVariable -Number "RITM0010001" -Name "mobile_devices_set" -Value $Rows
Replaces the rows of the multi-row variable set 'mobile_devices_set' on RITM0010001 with two rows. Columns that are left out of a row are set to an empty value.
```

### EXAMPLE 5
```powershell
$Rows = (Get-SNOWRITMVariableSet -Number "RITM0010001" -IncludeMultiRow).mobile_devices_set
$Rows[0].quantity = "5"
Set-SNOWRITMVariable -Number "RITM0010001" -Name "mobile_devices_set" -Value $Rows
Changes the quantity in the first row of a multi-row variable set, keeping the other rows. The rows can also be given as JSON, e.g -Value '[{"device_type":"iphone","quantity":"2"}]'
```

## PARAMETERS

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

### -Name
The variable name, or the internal name of a multi-row variable set

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Value
The new value.
For a multi-row variable set: all of its rows, as hashtables, objects (e.g from Get-SNOWRITMVariableSet -IncludeMultiRow) or a JSON array.
An empty array removes all rows.

```yaml
Type: System.Object
Parameter Sets: (All)
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -WhatIf
Shows what would happen if the cmdlet runs.
The cmdlet is not run.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases: wi

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Confirm
Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases: cf

Required: False
Position: Named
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

## NOTES
Multi-row variable set values are stored as text, as they would be by the catalog: reference columns take a sys_id and checkboxes take true or false.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWRITMVariable](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWRITMVariable)

