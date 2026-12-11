---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Install-SNOWCICDUpdateSet.md
schema: 2.0.0
---

# Install-SNOWCICDUpdateSet

## SYNOPSIS
Commits retrieved update sets

## SYNTAX

```
Install-SNOWCICDUpdateSet [-Sys_ID] <String[]> [-Force] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Commits one or more retrieved update sets (sys_remote_update_set).
Multiple update sets are committed in a single operation, in the order given.
Update sets must be previewed first unless -Force is used.
-Force also allows update sets to be committed out of order or again.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).

## EXAMPLES

### EXAMPLE 1
```powershell
Install-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
Commits a previewed update set and waits for the commit to finish
```

### EXAMPLE 2
```powershell
Install-SNOWCICDUpdateSet -Sys_ID "0a9f45ab9d415e10f877036c70ae5968","c2e89999c9e19e10f877184664aecd40" -Force
Commits two update sets in order, without requiring a preview
```

## PARAMETERS

### -Sys_ID
The sys_ids of the retrieved update sets (sys_remote_update_set) to commit, in commit order

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases: SysID, remote_update_set_id

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Force
Commits without a preview, out of order or again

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

[https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDUpdateSet](https://github.com/insomniacc/PSSnow/wiki/Install-SNOWCICDUpdateSet)

[https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest)

