---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWChangeApproval.md
schema: 2.0.0
---

# Set-SNOWChangeApproval

## SYNOPSIS
Approves or rejects a change request

## SYNTAX

```
Set-SNOWChangeApproval [-Sys_ID] <String> [-State] <String> [[-Comments] <String>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Approves or rejects the current user's approval for a change request.

## EXAMPLES

### EXAMPLE 1
```powershell
Set-SNOWChangeApproval -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -State Approved
Approves the change
```

### EXAMPLE 2
```powershell
Set-SNOWChangeApproval -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -State Rejected -Comments "Backout plan missing"
Rejects the change, comments are required when rejecting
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

### -State
The approval decision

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

### -Comments
Approval comments, required when rejecting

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

### -PassThru
Returns the result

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

PSCustomObject. The approval result (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWChangeApproval](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWChangeApproval)

[https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest](https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest)

