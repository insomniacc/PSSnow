---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Undo-SNOWCICDUpdateSet.md
schema: 2.0.0
---

# Undo-SNOWCICDUpdateSet

## SYNOPSIS
Backs out a committed update set

## SYNTAX

```
Undo-SNOWCICDUpdateSet [-Sys_ID] <String> [-KeepInstalls] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Backs out the changes made by a committed update set.
By default any batch installs performed during the commit are also rolled back, use -KeepInstalls to keep them.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).

## EXAMPLES

### EXAMPLE 1
```powershell
Undo-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae" -Confirm:$false | Get-SNOWCICDProgress -Wait
Backs out an update set and waits for the back out to finish
```

## PARAMETERS

### -Sys_ID
The sys_id of the committed update set (sys_update_set). The progress of Install-SNOWCICDUpdateSet can be piped in (local_update_set_id)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, update_set_id, local_update_set_id

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -KeepInstalls
Keeps any batch installs performed when the update set was committed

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

PSCustomObject. The CI/CD progress details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDUpdateSet](https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDUpdateSet)

[https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest)

