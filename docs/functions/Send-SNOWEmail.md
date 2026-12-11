---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Send-SNOWEmail.md
schema: 2.0.0
---

# Send-SNOWEmail

## SYNOPSIS
Sends an email from ServiceNow

## SYNTAX

```
Send-SNOWEmail [-To] <String[]> [[-Cc] <String[]>] [[-Bcc] <String[]>] [-Subject] <String> [[-Body] <String>]
 [-BodyAsHtml] [[-Table] <String>] [[-Sys_ID] <String>] [[-Headers] <Hashtable>] [[-Importance] <String>]
 [-PassThru] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Sends an email using the Email API, optionally associated with a record (e.g an incident), in which case it is shown in the record's activity.
Requires the email_api_send role.

## EXAMPLES

### EXAMPLE 1
```powershell
Send-SNOWEmail -To "bruce.wayne@example.com" -Subject "Maintenance tonight" -Body "Servers will be patched at 22:00"
Sends a plain text email
```

### EXAMPLE 2
```powershell
" -Cc "team@example.com" -Subject "Update" -Body "<b>Resolved</b>" -BodyAsHtml
Sends an HTML email associated with the incident
```

## PARAMETERS

### -To
Recipient addresses, e.g "user@example.com" or "User One \<user@example.com\>"

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Cc
Copied recipient addresses

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Bcc
Blind copied recipient addresses

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Subject
The email subject

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Body
The email body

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

### -BodyAsHtml
Sends the body as HTML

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

### -Table
The table of the record to associate the email with (e.g incident)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: sys_class_name, table_name

Required: False
Position: 6
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the record to associate the email with

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: table_record_id, SysID

Required: False
Position: 7
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Headers
Additional email headers

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Importance
The importance of the email (other values are rejected by ServiceNow)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:
Accepted values: low, normal, high

Required: False
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the created email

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

PSCustomObject. The created email id and links (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Send-SNOWEmail](https://github.com/insomniacc/PSSnow/wiki/Send-SNOWEmail)

[https://docs.servicenow.com/csh?topicname=email-api.html&version=latest](https://docs.servicenow.com/csh?topicname=email-api.html&version=latest)

