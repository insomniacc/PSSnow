---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Update-SNOWChangeImpactedService.md
schema: 2.0.0
---

# Update-SNOWChangeImpactedService

## SYNOPSIS
Refreshes the impacted services of a change request

## SYNTAX

```
Update-SNOWChangeImpactedService [-Sys_ID] <String> [-Wait] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Refreshes the impacted services of a change request based on its primary CI.
This is processed asynchronously, use -Wait to wait for the result.

## EXAMPLES

### EXAMPLE 1
```powershell
Update-SNOWChangeImpactedService -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -Wait
Refreshes the impacted services and waits for the result
```

## PARAMETERS

### -Sys_ID
The sys_id of the change request

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Wait
Waits for the asynchronous worker to finish and returns its result (see Get-SNOWChangeWorker)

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

PSCustomObject. The worker details, or the worker result with -Wait.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Update-SNOWChangeImpactedService](https://github.com/insomniacc/PSSnow/wiki/Update-SNOWChangeImpactedService)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

