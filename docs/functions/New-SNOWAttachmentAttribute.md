---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWAttachmentAttribute.md
schema: 2.0.0
---

# New-SNOWAttachmentAttribute

## SYNOPSIS
Adds an attribute to an attachment

## SYNTAX

```
New-SNOWAttachmentAttribute [-Sys_ID] <String> [-Key] <String> [-Value] <String> [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Adds a key value attribute to an attachment, e.g alt text for an image.
Use Set-SNOWAttachmentAttribute to change an existing attribute.

## EXAMPLES

### EXAMPLE 1
```powershell
New-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -Key "alt_text" -Value "Network diagram of the London office"
Adds alt text to an image attachment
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
The key of the attribute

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

### -Value
The value of the attribute

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the created attribute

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

PSCustomObject. The created attribute (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWAttachmentAttribute](https://github.com/insomniacc/PSSnow/wiki/New-SNOWAttachmentAttribute)

[https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest)

