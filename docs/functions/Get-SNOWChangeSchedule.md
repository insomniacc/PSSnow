---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChangeSchedule.md
schema: 2.0.0
---

# Get-SNOWChangeSchedule

## SYNOPSIS
Finds available time slots for a change request or CI

## SYNTAX

### Change (Default)
```
Get-SNOWChangeSchedule -Sys_ID <String> [-Wait] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### CI
```
Get-SNOWChangeSchedule -CI <String> -DurationSeconds <Int32> [-PlannedStart <DateTime>] [-Wait]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Starts a lookup of available time slots (based on blackout and maintenance schedules) for a change request, or for a CI and duration.
This is processed asynchronously, use -Wait to wait for the available slots.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWChangeSchedule -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -Wait
Returns the available time slots for the change
```

### EXAMPLE 2
```powershell
" -DurationSeconds 3600 -PlannedStart (Get-Date).AddDays(1) -Wait
Returns the available one hour time slots for a CI from tomorrow
```

## PARAMETERS

### -Sys_ID
The sys_id of the change request

```yaml
Type: System.String
Parameter Sets: Change
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -CI
The sys_id of a CI

```yaml
Type: System.String
Parameter Sets: CI
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -DurationSeconds
The duration of the change in seconds

```yaml
Type: System.Int32
Parameter Sets: CI
Aliases:

Required: True
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -PlannedStart
The earliest start time to consider (converted to UTC)

```yaml
Type: System.DateTime
Parameter Sets: CI
Aliases:

Required: False
Position: Named
Default value: None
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

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeSchedule](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeSchedule)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

