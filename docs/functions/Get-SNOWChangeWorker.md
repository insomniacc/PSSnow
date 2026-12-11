---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChangeWorker.md
schema: 2.0.0
---

# Get-SNOWChangeWorker

## SYNOPSIS
Retrieves the status and result of an asynchronous change worker

## SYNTAX

```
Get-SNOWChangeWorker [-Sys_ID] <String> [-Wait] [[-TimeoutSeconds] <Int32>] [[-PollSeconds] <Int32>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Some Change Management endpoints (CI association, schedules, impacted services) are processed asynchronously and return a worker.
This returns the worker state (Waiting, In-Progress, Complete, Error), messages and result.
-Wait polls until the worker has finished.

## EXAMPLES

### EXAMPLE 1
```powershell
(Get-SNOWChangeSchedule -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190").worker | Get-SNOWChangeWorker -Wait
Waits for the schedule lookup to finish and returns the result
```

## PARAMETERS

### -Sys_ID
The sys_id of the worker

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
Polls until the worker is complete or has failed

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

### -TimeoutSeconds
How long to wait for the worker with -Wait

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: 300
Accept pipeline input: False
Accept wildcard characters: False
```

### -PollSeconds
How often to poll the worker with -Wait

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: 2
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

PSCustomObject. The worker record.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeWorker](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeWorker)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

