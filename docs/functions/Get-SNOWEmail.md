---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWEmail.md
schema: 2.0.0
---

# Get-SNOWEmail

## SYNOPSIS
Retrieves an email from ServiceNow

## SYNTAX

```
Get-SNOWEmail [-Sys_ID] <String> [[-Fields] <String[]>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns the details of an email (recipients, subject, body, state etc.) using the Email API.
To search emails, use Get-SNOWObject -Table sys_email.

## EXAMPLES

### EXAMPLE 1
```powershell
Send-SNOWEmail -To "user@example.com" -Subject "Test" -Body "Test" -PassThru | Get-SNOWEmail
Sends an email and returns its details, including its state
```

## PARAMETERS

### -Sys_ID
The sys_id of the email

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: id, SysID

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Fields
Fields to return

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

PSCustomObject. The email details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWEmail](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWEmail)

[https://docs.servicenow.com/csh?topicname=email-api.html&version=latest](https://docs.servicenow.com/csh?topicname=email-api.html&version=latest)

