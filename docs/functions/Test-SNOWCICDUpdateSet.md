---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Test-SNOWCICDUpdateSet.md
schema: 2.0.0
---

# Test-SNOWCICDUpdateSet

## SYNOPSIS
Previews a retrieved update set

## SYNTAX

```
Test-SNOWCICDUpdateSet [-Sys_ID] <String> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Previews a retrieved update set (sys_remote_update_set) to find any problems or collisions before it is committed.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).

## EXAMPLES

### EXAMPLE 1
```powershell
Test-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
Previews a retrieved update set and waits for the preview to finish
```

## PARAMETERS

### -Sys_ID
The sys_id of the retrieved update set (sys_remote_update_set)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, remote_update_set_id

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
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

[https://github.com/insomniacc/PSSnow/wiki/Test-SNOWCICDUpdateSet](https://github.com/insomniacc/PSSnow/wiki/Test-SNOWCICDUpdateSet)

[https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest)

