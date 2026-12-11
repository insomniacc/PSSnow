---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCMDBInstance.md
schema: 2.0.0
---

# Get-SNOWCMDBInstance

## SYNOPSIS
Retrieves CMDB configuration items using the CMDB Instance API

## SYNTAX

### List (Default)
```
Get-SNOWCMDBInstance -ClassName <String> [-Query <String>] [-Limit <Int32>] [-Offset <Int32>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Instance
```
Get-SNOWCMDBInstance -ClassName <String> -Sys_ID <String> [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns a list of CIs (sys_id and name) for a CMDB class, or a single CI including its attributes and inbound/outbound relations.
Get-SNOWCMDBCI can be used to query the cmdb_ci table directly.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Query "nameSTARTSWITHlnx" -Limit 10
Returns up to 10 linux servers with names starting 'lnx'
```

### EXAMPLE 2
```powershell
Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a"
Returns the attributes and relations for a specific CI
```

## PARAMETERS

### -ClassName
The CMDB class, e.g cmdb_ci_linux_server

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: sys_class_name

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the CI, returns its attributes and relations

```yaml
Type: System.String
Parameter Sets: Instance
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Query
An encoded query, can be copied directly from the snow web gui

```yaml
Type: System.String
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of records to return

```yaml
Type: System.Int32
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip

```yaml
Type: System.Int32
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: 0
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

PSCustomObject. The CI record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBInstance](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBInstance)

[https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest)

