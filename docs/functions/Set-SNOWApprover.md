---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWApprover.md
schema: 2.0.0
---

# Set-SNOWApprover

## SYNOPSIS
Updates a sysapproval_approver record in SNOW

## SYNTAX

```
Set-SNOWApprover [[-approver] <String>] [[-comments] <String>] [[-document_id] <String>] [[-due_date] <String>]
 [[-expected_start] <String>] [[-group] <String>] [[-source_table] <String>] [[-state] <String>]
 [[-sysapproval] <String>] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] -Sys_ID <String>
 [-Properties <Hashtable>] [-InputDisplayValue] [-PassThru] [-AsBatchRequest] [<CommonParameters>]
```

## DESCRIPTION
Updates an approval in the sysapproval_approver table, e.g to approve or reject it, or change the decision.
ServiceNow ignores changes to approver and sysapproval after the approval is created, without an error: to reassign an approval, remove it (Remove-SNOWApprover) and add a new one (New-SNOWApprover).

## EXAMPLES

### EXAMPLE 1
```powershell
Set-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1" -state "approved" -comments "Approved, budget confirmed" -PassThru
Approves an approval with a comment
```

### EXAMPLE 2
```powershell
$RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
$Approver = Get-SNOWUser -user_name "abel.tuter"
Get-SNOWApprover -sysapproval $RITM.sys_id -approver $Approver.sys_id | Set-SNOWApprover -state "rejected" -comments "Not needed, a spare laptop is available"
Changes a user's decision on a requested item to rejected
```

### EXAMPLE 3
```powershell
$Approval = Get-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1"
New-SNOWApprover -sysapproval $Approval.sysapproval.value -approver (Get-SNOWUser -user_name "beth.anglin").sys_id -state "requested"
Remove-SNOWApprover -Sys_ID $Approval.sys_id -Confirm:$false
Reassigns an approval to another user (the approver of an existing approval cannot be changed)
```

## PARAMETERS

### -approver
Value for the 'approver' field.
ServiceNow ignores it after the approval is created, remove the approval and add a new one to reassign it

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
Comments added to the approval, e.g the reason for a decision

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

### -document_id
Value for the 'document_id' field.
ServiceNow does not save it through the Table API (its write ACL needs the maint role)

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

### -due_date
The date and time the approval is due, in the format yyyy-MM-dd HH:mm:ss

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

### -expected_start
The date and time the approval is expected to start, in the format yyyy-MM-dd HH:mm:ss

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

### -group
The sys_id of the group approval (sysapproval_group) this approval belongs to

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

### -source_table
The table of the task being approved, e.g sc_req_item or change_request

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

### -state
The approval state, i.e the decision: 'not requested', requested, approved, rejected, cancelled or not_required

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

### -sysapproval
Value for the 'sysapproval' field.
ServiceNow ignores it after the approval is created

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
Sets field values using display values, required when setting encrypted fields (e.g user_password)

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
Returns the updated record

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
Field names and values to set. Keys must match the field names (not labels)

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

### -Sys_ID
The sys_id of the record to update

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

PSCustomObject. The full table record/s.
## NOTES
Uses Set-SNOWObject as a template function.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWApprover](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWApprover)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

