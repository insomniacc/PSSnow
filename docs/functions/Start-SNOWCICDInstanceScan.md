---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Start-SNOWCICDInstanceScan.md
schema: 2.0.0
---

# Start-SNOWCICDInstanceScan

## SYNOPSIS
Starts an instance scan

## SYNTAX

### Full
```
Start-SNOWCICDInstanceScan [-Full] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### Point
```
Start-SNOWCICDInstanceScan -Table <String> -Sys_ID <String> [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

### UpdateSet
```
Start-SNOWCICDInstanceScan -Suite <String> -UpdateSet <String[]> [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

### ScopedApp
```
Start-SNOWCICDInstanceScan -Suite <String> -ScopedApp <String[]> [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

### Combo
```
Start-SNOWCICDInstanceScan -Combo <String> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Runs Instance Scan checks against the instance.
Supported scans are:
a full scan of all active checks (-Full), a point scan of a single record (-Table and -Sys_ID),
a suite scan against scoped applications (-Suite and -ScopedApp) or update sets (-Suite and -UpdateSet), and a re-run of a previous suite scan (-Combo).
Scans run asynchronously, use Get-SNOWCICDProgress -InstanceScan to track them.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Start-SNOWCICDInstanceScan -Full | Get-SNOWCICDProgress -InstanceScan -Wait -TimeoutSeconds 3600
Runs a full instance scan and waits for the result
```

### EXAMPLE 2
```powershell
Get-SNOWIncident -number "INC0010001" | Start-SNOWCICDInstanceScan -Table incident
Runs a point scan against an incident
```

### EXAMPLE 3
```powershell
Start-SNOWCICDInstanceScan -Suite "0f5e3c7d1b6e0010e2ad6283cc4bcb71" -ScopedApp "90eb8d3a1b1e1010e2ad6283cc4bcbd5"
Runs a suite of checks against a scoped application
```

## PARAMETERS

### -Full
Runs all active checks against the instance

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Full
Aliases:

Required: True
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Table
The table of the record to scan, e.g incident

```yaml
Type: System.String
Parameter Sets: Point
Aliases: sys_class_name

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the record to scan

```yaml
Type: System.String
Parameter Sets: Point
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Suite
The sys_id of the check suite (scan_check_suite)

```yaml
Type: System.String
Parameter Sets: UpdateSet, ScopedApp
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ScopedApp
The sys_ids of the scoped applications (sys_scope) to scan

```yaml
Type: System.String[]
Parameter Sets: ScopedApp
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -UpdateSet
The sys_ids of the update sets (sys_update_set) to scan

```yaml
Type: System.String[]
Parameter Sets: UpdateSet
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Combo
The sys_id of a previous suite scan (scan_combo) to run again

```yaml
Type: System.String
Parameter Sets: Combo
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

PSCustomObject. The CI/CD progress details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDInstanceScan](https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDInstanceScan)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

