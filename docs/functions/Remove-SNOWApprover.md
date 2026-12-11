---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Remove-SNOWApprover.md
schema: 2.0.0
---

# Remove-SNOWApprover

## SYNOPSIS
Removes a sysapproval_approver record in SNOW

## SYNTAX

```
Remove-SNOWApprover [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] -Sys_ID <String>
 [-RestrictDomain] [-AsBatchRequest] [<CommonParameters>]
```

## DESCRIPTION
Removes an approval from the sysapproval_approver table

## EXAMPLES

### EXAMPLE 1
```powershell
Remove-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1"
Removes a specific approval
```

### EXAMPLE 2
```powershell
$RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
Get-SNOWApprover -sysapproval $RITM.sys_id -state "requested" | Remove-SNOWApprover -Confirm:$false
Removes the outstanding approvals on a requested item
```

## PARAMETERS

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

### -RestrictDomain
Includes records from domains the logged in user is not configured to access (sysparm_query_no_domain)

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
The sys_id of the record to remove

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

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

## NOTES
Uses Remove-SNOWObject as a template function.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWApprover](https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWApprover)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

