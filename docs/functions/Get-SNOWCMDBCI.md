---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCMDBCI.md
schema: 2.0.0
---

# Get-SNOWCMDBCI

## SYNOPSIS
Retrieves a cmdb_ci record from SNOW

## SYNTAX

```
Get-SNOWCMDBCI [[-asset] <String>] [[-asset_tag] <String>] [[-assigned_to] <String>]
 [[-assignment_group] <String>] [[-attestation_score] <String>] [[-attestation_status] <String>]
 [[-attested] <Boolean>] [[-attested_by] <String>] [[-attributes] <String>] [[-business_unit] <String>]
 [[-can_print] <Boolean>] [[-category] <String>] [[-change_control] <String>] [[-comments] <String>]
 [[-company] <String>] [[-correlation_id] <String>] [[-cost] <String>] [[-cost_cc] <String>]
 [[-cost_center] <String>] [[-department] <String>] [[-discovery_source] <String>] [[-dns_domain] <String>]
 [[-due_in] <String>] [[-duplicate_of] <String>] [[-environment] <String>] [[-fault_count] <String>]
 [[-fqdn] <String>] [[-gl_account] <String>] [[-install_status] <String>] [[-invoice_number] <String>]
 [[-ip_address] <String>] [[-justification] <String>] [[-lease_id] <String>] [[-life_cycle_stage] <String>]
 [[-life_cycle_stage_status] <String>] [[-location] <String>] [[-mac_address] <String>]
 [[-maintenance_schedule] <String>] [[-managed_by] <String>] [[-managed_by_group] <String>]
 [[-manufacturer] <String>] [[-model_id] <String>] [[-model_number] <String>] [[-monitor] <Boolean>]
 [[-name] <String>] [[-operational_status] <String>] [[-owned_by] <String>] [[-po_number] <String>]
 [[-schedule] <String>] [[-serial_number] <String>] [[-short_description] <String>] [[-skip_sync] <Boolean>]
 [[-subcategory] <String>] [[-supported_by] <String>] [[-support_group] <String>] [[-unverified] <Boolean>]
 [[-vendor] <String>] [-ProgressAction <ActionPreference>] [-Sys_ID <String>] [-Query <String>]
 [-Fields <Array>] [-DisplayValue <String>] [-ExcludeReferenceLinks] [-Offset <Int32>] [-Limit <Int32>]
 [-RestrictDomain] [-SysParmView <String>] [<CommonParameters>]
```

## DESCRIPTION
Gets a record from the cmdb_ci table

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWCMDBCI -limit 1 -verbose
Returns a single record from cmdb_ci
```

## PARAMETERS

### -asset
Returns records where the 'asset' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -asset_tag
Returns records where the 'asset_tag' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -assigned_to
Returns records where the 'assigned_to' field matches this value.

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

### -assignment_group
Returns records where the 'assignment_group' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: change_group

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -attestation_score
Returns records where the 'attestation_score' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -attestation_status
Returns records where the 'attestation_status' field matches this value.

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

### -attested
Returns records where the 'attested' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 7
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -attested_by
Returns records where the 'attested_by' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -attributes
Returns records where the 'attributes' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -business_unit
Returns records where the 'business_unit' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 10
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -can_print
Returns records where the 'can_print' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 11
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -category
Returns records where the 'category' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 12
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -change_control
Returns records where the 'change_control' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: approval_group

Required: False
Position: 13
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -comments
Returns records where the 'comments' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 14
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -company
Returns records where the 'company' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 15
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -correlation_id
Returns records where the 'correlation_id' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 16
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cost
Returns records where the 'cost' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 17
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cost_cc
Returns records where the 'cost_cc' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: cost_currency

Required: False
Position: 18
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cost_center
Returns records where the 'cost_center' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 19
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -department
Returns records where the 'department' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 20
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -discovery_source
Returns records where the 'discovery_source' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 21
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -dns_domain
Returns records where the 'dns_domain' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 22
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -due_in
Returns records where the 'due_in' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 23
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -duplicate_of
Returns records where the 'duplicate_of' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 24
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -environment
Returns records where the 'environment' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 25
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -fault_count
Returns records where the 'fault_count' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 26
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -fqdn
Returns records where the 'fqdn' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: fully_qualified_domain_name

Required: False
Position: 27
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -gl_account
Returns records where the 'gl_account' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 28
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -install_status
Returns records where the 'install_status' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 29
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -invoice_number
Returns records where the 'invoice_number' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 30
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ip_address
Returns records where the 'ip_address' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 31
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -justification
Returns records where the 'justification' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 32
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -lease_id
Returns records where the 'lease_id' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: lease_contract

Required: False
Position: 33
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -life_cycle_stage
Returns records where the 'life_cycle_stage' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 34
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -life_cycle_stage_status
Returns records where the 'life_cycle_stage_status' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 35
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -location
Returns records where the 'location' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 36
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -mac_address
Returns records where the 'mac_address' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 37
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -maintenance_schedule
Returns records where the 'maintenance_schedule' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 38
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -managed_by
Returns records where the 'managed_by' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 39
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -managed_by_group
Returns records where the 'managed_by_group' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 40
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -manufacturer
Returns records where the 'manufacturer' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 41
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -model_id
Returns records where the 'model_id' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 42
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -model_number
Returns records where the 'model_number' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 43
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -monitor
Returns records where the 'monitor' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 44
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -name
Returns records where the 'name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 45
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -operational_status
Returns records where the 'operational_status' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 46
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -owned_by
Returns records where the 'owned_by' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 47
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -po_number
Returns records where the 'po_number' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 48
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -schedule
Returns records where the 'schedule' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 49
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -serial_number
Returns records where the 'serial_number' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 50
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -short_description
Returns records where the 'short_description' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: description

Required: False
Position: 51
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -skip_sync
Returns records where the 'skip_sync' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 52
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -subcategory
Returns records where the 'subcategory' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 53
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -supported_by
Returns records where the 'supported_by' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 54
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -support_group
Returns records where the 'support_group' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 55
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -unverified
Returns records where the 'unverified' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: requires_verification

Required: False
Position: 56
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -vendor
Returns records where the 'vendor' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 57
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

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBCI](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBCI)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

