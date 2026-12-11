---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Sync-SNOWCICDSourceControl.md
schema: 2.0.0
---

# Sync-SNOWCICDSourceControl

## SYNOPSIS
Applies source control changes to an application

## SYNTAX

### Scope (Default)
```
Sync-SNOWCICDSourceControl -Scope <String> [-Branch <String>] [-AutoUpgradeBaseApp <Boolean>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### SysID
```
Sync-SNOWCICDSourceControl -Sys_ID <String> [-Branch <String>] [-AutoUpgradeBaseApp <Boolean>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Stash
```
Sync-SNOWCICDSourceControl -Stash <String> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Applies the changes from a source control branch to a local application or application customization.
Unsaved App Engine Studio changes are saved as a stash, which is returned in links.stash by Get-SNOWCICDProgress and can be applied later with -Stash.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Sync-SNOWCICDSourceControl -Scope "x_acme_app" -Branch "release/1.1" | Get-SNOWCICDProgress -Wait
Applies the changes from a branch and waits for them to be applied
```

### EXAMPLE 2
```powershell
Sync-SNOWCICDSourceControl -Stash "e3b0d3e91b5e1010e2ad6283cc4bcb2a"
Applies a previously saved stash
```

## PARAMETERS

### -Scope
The scope name of the application, e.g x_acme_app

```yaml
Type: System.String
Parameter Sets: Scope
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the application

```yaml
Type: System.String
Parameter Sets: SysID
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Branch
The source control branch, defaults to the default branch

```yaml
Type: System.String
Parameter Sets: Scope, SysID
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -AutoUpgradeBaseApp
For application customizations, upgrades the base application if required (the instance default is true)

```yaml
Type: System.Boolean
Parameter Sets: Scope, SysID
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Stash
The id of a saved stash (links.stash.id from Get-SNOWCICDProgress) to apply

```yaml
Type: System.String
Parameter Sets: Stash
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

[https://github.com/insomniacc/PSSnow/wiki/Sync-SNOWCICDSourceControl](https://github.com/insomniacc/PSSnow/wiki/Sync-SNOWCICDSourceControl)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

