---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChange.md
schema: 2.0.0
---

# Get-SNOWChange

## SYNOPSIS
Retrieves change requests using the Change Management API

## SYNTAX

### List (Default)
```
Get-SNOWChange [-Type <String>] [-Query <String>] [-TextSearch <String>] [-Order <String>] [-Limit <Int32>]
 [-Offset <Int32>] [-DisplayValue <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Change
```
Get-SNOWChange -Sys_ID <String> [-Type <String>] [-DisplayValue <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns change requests, optionally filtered by type (normal, emergency, standard).
Use -DisplayValue to return display values.
Get-SNOWChangeRequest can be used to query the change_request table directly.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWChange -Type Emergency -Query "active=true" -Limit 10
Returns up to 10 active emergency changes
```

### EXAMPLE 2
```powershell
Get-SNOWChange -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -DisplayValue true
Returns a specific change with display values (e.g names rather than sys_ids for reference fields)
```

### EXAMPLE 3
```powershell
Get-SNOWChange -Query "number=CHG0030001" | Set-SNOWChange -Properties @{work_notes = "Updated from PowerShell"}
Changes can be piped into other change commands
```

## PARAMETERS

### -Sys_ID
The sys_id of a change request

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

### -Type
Only return changes of this type

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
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

### -TextSearch
Text to search for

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

### -Order
Field to order the results by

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
Maximum number of records to return (ServiceNow default 500)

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

### -DisplayValue
Returns field values (false, default), display values (true) or both as objects with value and display_value (all)

```yaml
Type: System.String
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

PSCustomObject. The change request record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChange](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChange)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

