---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWChangeCI.md
schema: 2.0.0
---

# Get-SNOWChangeCI

## SYNOPSIS
Retrieves the CIs associated with a change request

## SYNTAX

```
Get-SNOWChangeCI [-Sys_ID] <String> [-AssociationType] <String> [[-Query] <String>] [[-Limit] <Int32>]
 [[-Offset] <Int32>] [[-DisplayValue] <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the affected CIs, impacted services or service offerings associated with a change request.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWChangeCI -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -AssociationType Affected
Returns the affected CIs for the change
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

### -Query
An encoded query, can be copied directly from the snow web gui

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of records to return

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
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
Position: 6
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

PSCustomObject. The associated CI record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeCI](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeCI)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

