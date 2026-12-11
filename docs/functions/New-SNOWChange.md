---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWChange.md
schema: 2.0.0
---

# New-SNOWChange

## SYNOPSIS
Creates a change request using the Change Management API

## SYNTAX

### Type (Default)
```
New-SNOWChange [-Type <String>] [-Properties <Hashtable>] [-DisplayValue <String>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Model
```
New-SNOWChange -Model <String> [-Properties <Hashtable>] [-DisplayValue <String>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Template
```
New-SNOWChange -StandardTemplate <String> [-Properties <Hashtable>] [-DisplayValue <String>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Creates a normal or emergency change (from the default template), a change based on a change model, or a standard change from a standard change template.
Fields that do not exist or cannot be set are ignored by ServiceNow and listed in the response (__meta.ignoredFields).

## EXAMPLES

### EXAMPLE 1
```powershell
"} -PassThru
Creates an emergency change
```

### EXAMPLE 2
```powershell
Get-SNOWStandardChangeTemplate -TextSearch "Reboot" | Select-Object -First 1 | ForEach-Object { New-SNOWChange -StandardTemplate $_.sys_id -Properties @{short_description = "Reboot lnx01"} -PassThru }
Creates a standard change from a template
```

### EXAMPLE 3
```powershell
New-SNOWChange -Model "Normal" -Properties @{short_description = "Upgrade database"} -PassThru
Creates a change based on a change model (name or sys_id)
```

## PARAMETERS

### -Type
The type of change to create from the default template

```yaml
Type: System.String
Parameter Sets: Type
Aliases:

Required: False
Position: Named
Default value: Normal
Accept pipeline input: False
Accept wildcard characters: False
```

### -Model
The change model name or sys_id (see Get-SNOWChangeModel)

```yaml
Type: System.String
Parameter Sets: Model
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -StandardTemplate
The sys_id of a standard change template (see Get-SNOWStandardChangeTemplate)

```yaml
Type: System.String
Parameter Sets: Template
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Properties
Field names and values for the new change

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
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

### -PassThru
Returns the created change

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

PSCustomObject. The created change request (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWChange](https://github.com/insomniacc/PSSnow/wiki/New-SNOWChange)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

