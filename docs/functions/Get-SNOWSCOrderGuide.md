---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCOrderGuide.md
schema: 2.0.0
---

# Get-SNOWSCOrderGuide

## SYNOPSIS
Retrieves a sc_cat_item_guide record from SNOW

## SYNTAX

```
Get-SNOWSCOrderGuide [[-cascade] <Boolean>] [[-include_items] <Boolean>] [[-order_to_cart] <Boolean>]
 [[-script] <String>] [[-two_step] <Boolean>] [[-validator] <String>] [-ProgressAction <ActionPreference>]
 [-Sys_ID <String>] [-Query <String>] [-Fields <Array>] [-DisplayValue <String>] [-ExcludeReferenceLinks]
 [-Offset <Int32>] [-Limit <Int32>] [-RestrictDomain] [-SysParmView <String>] [<CommonParameters>]
```

## DESCRIPTION
Gets a record from the sc_cat_item_guide table

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCOrderGuide -limit 1 -verbose
Returns a single record from sc_cat_item_guide
```

## PARAMETERS

### -cascade
Returns records where the 'cascade' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: cascade_variables

Required: False
Position: 1
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -include_items
Returns records where the 'include_items' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: show_include_toggle

Required: False
Position: 2
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -order_to_cart
Returns records where the 'order_to_cart' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -script
Returns records where the 'script' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -two_step
Returns records where the 'two_step' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -validator
Returns records where the 'validator' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 6
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -DisplayValue
The query returns either the display value, the actual value in the database, or both.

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

### -ExcludeReferenceLinks
Removes http links from reference fields

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Fields
Which fields should be returned

```yaml
Type: System.Array
Parameter Sets: (All)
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
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip, disables automatic pagination

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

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

### -Query
Can be copied directly from the snow web gui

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

### -RestrictDomain
Includes records from domains the logged in user is not configured to access (sysparm_query_no_domain). Only available to system administrators or the query_no_domain_table_api role.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of a record to return directly

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: False
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -SysParmView
UI view for which to render the data. Determines the fields returned in the response.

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

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

PSCustomObject. The full table record/s.
## NOTES
Uses Get-SNOWObject as a template function.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCOrderGuide](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCOrderGuide)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

