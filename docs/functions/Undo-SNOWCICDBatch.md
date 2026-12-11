---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Undo-SNOWCICDBatch.md
schema: 2.0.0
---

# Undo-SNOWCICDBatch

## SYNOPSIS
Rolls back a batch install

## SYNTAX

### ID (Default)
```
Undo-SNOWCICDBatch -ID <String> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Links
```
Undo-SNOWCICDBatch -Links <PSObject> [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Rolls back all the packages installed by Install-SNOWCICDBatch, using the rollback id (links.rollback.id) from the batch install response.
The rollback runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
$Batch | Undo-SNOWCICDBatch -Confirm:$false | Get-SNOWCICDProgress -Wait
Rolls back a batch install and waits for the rollback to finish
```

### EXAMPLE 2
```powershell
Undo-SNOWCICDBatch -ID "a4fae8911bdc00103d374087bc4bcbbd"
Rolls back a batch install by rollback id
```

## PARAMETERS

### -ID
The rollback id (links.rollback.id) returned by Install-SNOWCICDBatch

```yaml
Type: System.String
Parameter Sets: ID
Aliases: rollback_id

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Links
The links of a batch install response, used when piping the response of Install-SNOWCICDBatch

```yaml
Type: System.Management.Automation.PSObject
Parameter Sets: Links
Aliases:

Required: True
Position: Named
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

[https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDBatch](https://github.com/insomniacc/PSSnow/wiki/Undo-SNOWCICDBatch)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

