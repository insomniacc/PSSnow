---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Install-SNOWCICDApp.md
schema: 2.0.0
---

# Install-SNOWCICDApp

## SYNOPSIS
Installs an application from the application repository

## SYNTAX

### Scope (Default)
```
Install-SNOWCICDApp -Scope <String> [-Version <String>] [-BaseAppVersion <String>]
 [-AutoUpgradeBaseApp <Boolean>] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### SysID
```
Install-SNOWCICDApp -Sys_ID <String> [-Version <String>] [-BaseAppVersion <String>]
 [-AutoUpgradeBaseApp <Boolean>] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Installs the specified application (or application customization) version from the application repository onto the instance.
The install runs asynchronously, use Get-SNOWCICDProgress to track it.
The response includes rollback_version, the version that was previously installed (if any).
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.2" | Get-SNOWCICDProgress -Wait
Installs version 1.0.2 of an application and waits for the install to finish
```

### EXAMPLE 2
```powershell
Install-SNOWCICDApp -Sys_ID "90eb8d3a1b1e1010e2ad6283cc4bcbd5" -Version "1.1.0" -AutoUpgradeBaseApp $true
Installs an application customization, upgrading the base application if required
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
The version to install, defaults to the latest version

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

### -BaseAppVersion
The base application version to install, do not use when installing an application customization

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

### -AutoUpgradeBaseApp
When installing an application customization, upgrades the base application to the recommended version if required

```yaml
Type: System.Boolean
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

PSCustomObject. The CI/CD progress details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDApp](https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDApp)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

