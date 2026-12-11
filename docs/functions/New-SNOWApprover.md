---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWApprover.md
schema: 2.0.0
---

# New-SNOWApprover

## SYNOPSIS
Creates a sysapproval_approver record in SNOW

## SYNTAX

```
New-SNOWApprover [[-approver] <String>] [[-comments] <String>] [[-due_date] <String>]
 [[-expected_start] <String>] [[-group] <String>] [[-source_table] <String>] [[-state] <String>]
 [[-sysapproval] <String>] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [-Properties <Hashtable>]
 [-InputDisplayValue] [-PassThru] [-AsBatchRequest] [<CommonParameters>]
```

## DESCRIPTION
Adds an approver to a request, requested item, catalog task, change request or standard change proposal.
ServiceNow only lets approver and sysapproval be set when the approval is created, and (out of the box) only for those task types: for any other task (e.g an incident) the approval is created with both fields empty, without an error.
With -PassThru a warning is written when this happens.
The approval is linked to the task with -sysapproval, which is required.
document_id cannot be set through the Table API (its write ACL needs the maint role), so approvals on non task records cannot be created this way.
The approver cannot be changed afterwards: to reassign an approval, remove it and add a new one.
Adding an approval does not change the task's own approval field or start its flow or workflow; whether approving it moves the task on depends on how that task is processed.

## EXAMPLES

### EXAMPLE 1
```powershell
$RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
$Approver = Get-SNOWUser -user_name "abel.tuter"
New-SNOWApprover -sysapproval $RITM.sys_id -approver $Approver.sys_id -source_table "sc_req_item" -state "requested" -PassThru
Adds Abel Tuter as an approver on a requested item
```

### EXAMPLE 2
```powershell
New-SNOWApprover -sysapproval "CHG0030001" -approver "Abel Tuter" -source_table "change_request" -state "requested" -InputDisplayValue -PassThru
Adds an approver to a change request using display values
```

## PARAMETERS

### -approver
The sys_id of the user who approves (or their name, with -InputDisplayValue).
Can only be set when the approval is created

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

### -comments
Comments added to the approval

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

### -due_date
The date and time the approval is due, in the format yyyy-MM-dd HH:mm:ss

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

### -expected_start
The date and time the approval is expected to start, in the format yyyy-MM-dd HH:mm:ss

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

### -group
The sys_id of the group approval (sysapproval_group) this approval belongs to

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

### -source_table
The table of the task being approved, e.g sc_req_item or change_request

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

### -state
The approval state: 'not requested', requested, approved, rejected, cancelled or not_required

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

### -sysapproval
The sys_id of the task to approve (or its number, with -InputDisplayValue): a request, requested item, catalog task, change request or standard change proposal.
Required, either as this parameter or in -Properties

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

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWApprover](https://github.com/insomniacc/PSSnow/wiki/New-SNOWApprover)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

