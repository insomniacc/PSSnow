---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChangeState.md
schema: 2.0.0
---

# Get-SNOWChangeState

## SYNOPSIS
Retrieves the states a change request can move to

## SYNTAX

```
Get-SNOWChangeState [-Sys_ID] <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the available states (including the current state) for a change request, with the transition details and the conditions that must be met.

## EXAMPLES

### EXAMPLE 1
```powershell
(Get-SNOWChangeState -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190").available_states
Returns the state values the change can move to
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

PSCustomObject. available_states, state_transitions and state_label.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeState](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeState)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

