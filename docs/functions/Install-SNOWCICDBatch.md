---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Install-SNOWCICDBatch.md
schema: 2.0.0
---

# Install-SNOWCICDBatch

## SYNOPSIS
Installs a batch of applications and plugins

## SYNTAX

```
Install-SNOWCICDBatch [-Name] <String> [-Package] <Object[]> [[-Notes] <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Installs multiple applications and/or plugins in a single batch.
Each package needs an id (application sys_id or plugin id) and a type (application or plugin).
Applications also need a requested_version.
Optional package properties are load_demo_data, notes and requested_customization_version.
The install runs asynchronously, use Get-SNOWCICDProgress to track it, Get-SNOWCICDBatchResult for the results and Undo-SNOWCICDBatch to roll it back.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
$Packages = @(
    @{ id = "90eb8d3a1b1e1010e2ad6283cc4bcbd5"; type = "application"; requested_version = "1.0.2"; load_demo_data = $true }
    @{ id = "com.glide.continuousdelivery"; type = "plugin" }
)
$Batch = Install-SNOWCICDBatch -Name "Release 42" -Package $Packages -Notes "Quarterly release"
$Batch | Get-SNOWCICDProgress -Wait | Get-SNOWCICDBatchResult
Installs an application and a plugin, waits for the batch to finish and returns the results
```

## PARAMETERS

### -Name
A descriptive name for the batch

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Package
The packages to install, as hashtables or objects with id, type and (for applications) requested_version

```yaml
Type: System.Object[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Notes
Notes for the batch

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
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

PSCustomObject. The CI/CD progress details, including links to the results and rollback.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDBatch](https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDBatch)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

