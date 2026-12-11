---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWChangeRequest.md
schema: 2.0.0
---

# New-SNOWChangeRequest

## SYNOPSIS
Creates a change_request record in SNOW

## SYNTAX

```
New-SNOWChangeRequest [[-backout_plan] <String>] [[-cab_date_time] <String>] [[-cab_delegate] <String>]
 [[-cab_recommendation] <String>] [[-cab_required] <Boolean>] [[-category] <String>] [[-change_plan] <String>]
 [[-chg_model] <String>] [[-close_code] <String>] [[-end_date] <String>] [[-implementation_plan] <String>]
 [[-justification] <String>] [[-on_hold] <Boolean>] [[-on_hold_reason] <String>] [[-on_hold_task] <String>]
 [[-outside_maintenance_schedule] <Boolean>] [[-phase] <String>] [[-phase_state] <String>]
 [[-production_system] <Boolean>] [[-reason] <String>] [[-requested_by] <String>]
 [[-requested_by_date] <String>] [[-review_comments] <String>] [[-review_date] <String>]
 [[-review_status] <String>] [[-risk] <String>] [[-risk_impact_analysis] <String>] [[-scope] <String>]
 [[-start_date] <String>] [[-test_plan] <String>] [[-type] <String>] [[-unauthorized] <Boolean>]
 [[-active] <Boolean>] [[-activity_due] <String>] [[-additional_assignee_list] <String>] [[-approval] <String>]
 [[-approval_history] <String>] [[-approval_set] <String>] [[-assigned_to] <String>]
 [[-assignment_group] <String>] [[-business_service] <String>] [[-closed_at] <String>] [[-closed_by] <String>]
 [[-close_notes] <String>] [[-cmdb_ci] <String>] [[-comments] <String>] [[-comments_and_work_notes] <String>]
 [[-company] <String>] [[-contact_type] <String>] [[-contract] <String>] [[-correlation_display] <String>]
 [[-correlation_id] <String>] [[-delivery_plan] <String>] [[-delivery_task] <String>] [[-description] <String>]
 [[-due_date] <String>] [[-expected_start] <String>] [[-follow_up] <String>] [[-group_list] <String>]
 [[-impact] <String>] [[-knowledge] <Boolean>] [[-location] <String>] [[-made_sla] <Boolean>]
 [[-opened_at] <String>] [[-opened_by] <String>] [[-order] <String>] [[-parent] <String>]
 [[-priority] <String>] [[-reassignment_count] <String>] [[-service_offering] <String>]
 [[-short_description] <String>] [[-sla_due] <String>] [[-state] <String>] [[-time_worked] <String>]
 [[-universal_request] <String>] [[-upon_approval] <String>] [[-upon_reject] <String>] [[-urgency] <String>]
 [[-user_input] <String>] [[-watch_list] <String>] [[-work_end] <String>] [[-work_notes] <String>]
 [[-work_notes_list] <String>] [[-work_start] <String>] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [-Properties <Hashtable>] [-InputDisplayValue] [-PassThru] [-AsBatchRequest] [<CommonParameters>]
```

## DESCRIPTION
Creates a record in the change_request table

## EXAMPLES

### EXAMPLE 1
```powershell
"="<value>"} -PassThru
Creates a single record in change_request and returns the new record with SysID
```

## PARAMETERS

### -backout_plan
Value for the 'backout_plan' field.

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

### -cab_date_time
Value for the 'cab_date_time' field.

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

### -cab_delegate
Value for the 'cab_delegate' field.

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

### -cab_recommendation
Value for the 'cab_recommendation' field.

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

### -cab_required
Value for the 'cab_required' field.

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

### -category
Value for the 'category' field.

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

### -change_plan
Value for the 'change_plan' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 7
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -chg_model
Value for the 'chg_model' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: model

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -close_code
Value for the 'close_code' field.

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

### -end_date
Value for the 'end_date' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: planned_end_date

Required: False
Position: 10
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -implementation_plan
Value for the 'implementation_plan' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 11
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -justification
Value for the 'justification' field.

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

### -on_hold
Value for the 'on_hold' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 13
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -on_hold_reason
Value for the 'on_hold_reason' field.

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

### -on_hold_task
Value for the 'on_hold_task' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: on_hold_change_tasks

Required: False
Position: 15
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -outside_maintenance_schedule
Value for the 'outside_maintenance_schedule' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 16
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -phase
Value for the 'phase' field.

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

### -phase_state
Value for the 'phase_state' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 18
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -production_system
Value for the 'production_system' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 19
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -reason
Value for the 'reason' field.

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

### -requested_by
Value for the 'requested_by' field.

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

### -requested_by_date
Value for the 'requested_by_date' field.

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

### -review_comments
Value for the 'review_comments' field.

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

### -review_date
Value for the 'review_date' field.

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

### -review_status
Value for the 'review_status' field.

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

### -risk
Value for the 'risk' field.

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

### -risk_impact_analysis
Value for the 'risk_impact_analysis' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: risk_and_impact_analysis

Required: False
Position: 27
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -scope
Value for the 'scope' field.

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

### -start_date
Value for the 'start_date' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: planned_start_date

Required: False
Position: 29
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -test_plan
Value for the 'test_plan' field.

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

### -type
Value for the 'type' field.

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

### -unauthorized
Value for the 'unauthorized' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 32
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -active
Value for the 'active' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 33
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -activity_due
Value for the 'activity_due' field.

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

### -additional_assignee_list
Value for the 'additional_assignee_list' field.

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

### -approval
Value for the 'approval' field.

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

### -approval_history
Value for the 'approval_history' field.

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

### -approval_set
Value for the 'approval_set' field.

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

### -assigned_to
Value for the 'assigned_to' field.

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

### -assignment_group
Value for the 'assignment_group' field.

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

### -business_service
Value for the 'business_service' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: service

Required: False
Position: 41
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -closed_at
Value for the 'closed_at' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: closed

Required: False
Position: 42
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -closed_by
Value for the 'closed_by' field.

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

### -close_notes
Value for the 'close_notes' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 44
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cmdb_ci
Value for the 'cmdb_ci' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: configuration_item

Required: False
Position: 45
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -comments
Value for the 'comments' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: additional_comments

Required: False
Position: 46
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -comments_and_work_notes
Value for the 'comments_and_work_notes' field.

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

### -company
Value for the 'company' field.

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

### -contact_type
Value for the 'contact_type' field.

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

### -contract
Value for the 'contract' field.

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

### -correlation_display
Value for the 'correlation_display' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 51
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -correlation_id
Value for the 'correlation_id' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 52
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -delivery_plan
Value for the 'delivery_plan' field.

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

### -delivery_task
Value for the 'delivery_task' field.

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

### -description
Value for the 'description' field.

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

### -due_date
Value for the 'due_date' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 56
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -expected_start
Value for the 'expected_start' field.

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

### -follow_up
Value for the 'follow_up' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 58
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -group_list
Value for the 'group_list' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 59
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -impact
Value for the 'impact' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 60
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -knowledge
Value for the 'knowledge' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 61
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -location
Value for the 'location' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 62
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -made_sla
Value for the 'made_sla' field.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 63
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -opened_at
Value for the 'opened_at' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: opened

Required: False
Position: 64
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -opened_by
Value for the 'opened_by' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 65
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -order
Value for the 'order' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 66
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -parent
Value for the 'parent' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 67
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -priority
Value for the 'priority' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 68
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -reassignment_count
Value for the 'reassignment_count' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 69
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -service_offering
Value for the 'service_offering' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 70
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -short_description
Value for the 'short_description' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 71
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -sla_due
Value for the 'sla_due' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 72
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -state
Value for the 'state' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 73
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -time_worked
Value for the 'time_worked' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 74
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -universal_request
Value for the 'universal_request' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 75
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -upon_approval
Value for the 'upon_approval' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 76
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -upon_reject
Value for the 'upon_reject' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 77
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -urgency
Value for the 'urgency' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 78
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -user_input
Value for the 'user_input' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 79
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -watch_list
Value for the 'watch_list' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 80
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -work_end
Value for the 'work_end' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: actual_end

Required: False
Position: 81
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -work_notes
Value for the 'work_notes' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 82
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -work_notes_list
Value for the 'work_notes_list' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 83
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -work_start
Value for the 'work_start' field.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: actual_start

Required: False
Position: 84
Default value: None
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

### -AsBatchRequest
Returns the request for Invoke-SNOWBatch instead of making the call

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

### -InputDisplayValue
This flag is required when setting encrypted fields (e.g user_password)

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

### -PassThru
Returns the created record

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

### -Properties
Keys must exactly match the names in the snow table. Not the display values in the web front end. Case sensitive.

```yaml
Type: System.Collections.Hashtable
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

PSCustomObject. The full table record/s (-PassThru only).
## NOTES
Uses New-SNOWObject as a template function.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWChangeRequest](https://github.com/insomniacc/PSSnow/wiki/New-SNOWChangeRequest)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

