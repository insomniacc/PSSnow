---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Add-SNOWChangeCI.md
schema: 2.0.0
---

# Add-SNOWChangeCI

## SYNOPSIS
Associates CIs with a change request

## SYNTAX

```
Add-SNOWChangeCI [-Sys_ID] <String> [-AssociationType] <String> [-CI] <String[]> [-RefreshImpactedServices]
 [-Wait] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Associates CIs with a change request as affected CIs, impacted services or service offerings.
This is processed asynchronously, use -Wait to wait for the result.

## EXAMPLES

### EXAMPLE 1
```powershell
","<ci sys_id>" -RefreshImpactedServices -Wait
Adds two affected CIs, refreshes the impacted services and waits for the result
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

### -AssociationType
The type of association: affected CIs, impacted services or service offerings

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -CI
The sys_ids of the CIs to associate

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -RefreshImpactedServices
Refreshes the impacted services based on the primary CI (affected CIs only)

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

[https://github.com/insomniacc/PSSnow/wiki/Add-SNOWChangeCI](https://github.com/insomniacc/PSSnow/wiki/Add-SNOWChangeCI)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

