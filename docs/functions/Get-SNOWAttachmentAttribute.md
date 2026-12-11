---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWAttachmentAttribute.md
schema: 2.0.0
---

# Get-SNOWAttachmentAttribute

## SYNOPSIS
Retrieves the attributes of an attachment

## SYNTAX

```
Get-SNOWAttachmentAttribute [-Sys_ID] <String> [[-Key] <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns all attributes (key value pairs, e.g alt text) of an attachment, or a single attribute with -Key.
Each attribute includes attachment_sys_id so it can be piped to Set-SNOWAttachmentAttribute or Remove-SNOWAttachmentAttribute.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0"
Returns all attributes of an attachment
```

### EXAMPLE 2
```powershell
Get-SNOWIncident -number "INC0010001" | Get-SNOWAttachment | Get-SNOWAttachmentAttribute -Key "alt_text"
Returns the alt_text attribute of each attachment on an incident
```

## PARAMETERS

### -Sys_ID
The sys_id of the attachment

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, attachment_sys_id

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Key
The key of a single attribute to return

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

PSCustomObject. key, value and attachment_sys_id.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachmentAttribute](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachmentAttribute)

[https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest)

