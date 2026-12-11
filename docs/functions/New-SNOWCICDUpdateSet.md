---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWCICDUpdateSet.md
schema: 2.0.0
---

# New-SNOWCICDUpdateSet

## SYNOPSIS
Creates an update set

## SYNTAX

### Scope (Default)
```
New-SNOWCICDUpdateSet -Name <String> -Scope <String> [-Description <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### SysID
```
New-SNOWCICDUpdateSet -Name <String> -Sys_ID <String> [-Description <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Creates a new update set in the specified application scope.
Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).

## EXAMPLES

### EXAMPLE 1
```powershell
(New-SNOWCICDUpdateSet -Name "CHG0040007 - Approval changes" -Scope "global" -Description "Approval workflow changes").update_set_id
Creates an update set in the global scope and returns its sys_id
```

## PARAMETERS

### -Name
The name of the update set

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

### -Scope
The scope name of the application, e.g global or x_acme_app

```yaml
Type: System.String
Parameter Sets: Scope
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the application (sys_scope)

```yaml
Type: System.String
Parameter Sets: SysID
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Description
The description of the update set

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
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

PSCustomObject. The status details and update_set_id, the sys_id of the new update set.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWCICDUpdateSet](https://github.com/insomniacc/PSSnow/wiki/New-SNOWCICDUpdateSet)

[https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest)

