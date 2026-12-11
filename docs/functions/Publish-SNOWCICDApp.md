---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Publish-SNOWCICDApp.md
schema: 2.0.0
---

# Publish-SNOWCICDApp

## SYNOPSIS
Publishes an application to the application repository

## SYNTAX

### Scope (Default)
```
Publish-SNOWCICDApp -Scope <String> [-Version <String>] [-DevNotes <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### SysID
```
Publish-SNOWCICDApp -Sys_ID <String> [-Version <String>] [-DevNotes <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Publishes the specified application (or application customization) and its artifacts to the application repository, so it can be installed on other instances.
If no version is specified, the current local version is used, which fails if that version already exists in the repository.
The publish runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Publish-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3" -DevNotes "Fixes the approval workflow" | Get-SNOWCICDProgress -Wait
Publishes version 1.0.3 of an application and waits for it to finish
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

### -Version
The version to publish, defaults to the current local version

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

### -DevNotes
Developer notes for the published version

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

PSCustomObject. The CI/CD progress details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Publish-SNOWCICDApp](https://github.com/insomniacc/PSSnow/wiki/Publish-SNOWCICDApp)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

