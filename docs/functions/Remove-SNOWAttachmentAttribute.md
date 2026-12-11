---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Remove-SNOWAttachmentAttribute.md
schema: 2.0.0
---

# Remove-SNOWAttachmentAttribute

## SYNOPSIS
Removes attributes from an attachment

## SYNTAX

### Key (Default)
```
Remove-SNOWAttachmentAttribute -Sys_ID <String> -Key <String> [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

### All
```
Remove-SNOWAttachmentAttribute -Sys_ID <String> [-All] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Deletes a single attribute of an attachment with -Key, or all of its attributes with -All.

## EXAMPLES

### EXAMPLE 1
```powershell
Remove-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -Key "alt_text"
Removes the alt text from an attachment
```

### EXAMPLE 2
```powershell
Remove-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -All -Confirm:$false
Removes all attributes from an attachment
```

## PARAMETERS

### -Sys_ID
The sys_id of the attachment

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, attachment_sys_id

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Key
The key of the attribute to remove

```yaml
Type: System.String
Parameter Sets: Key
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -All
Removes all attributes from the attachment

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: All
Aliases:

Required: True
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

## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWAttachmentAttribute](https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWAttachmentAttribute)

[https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest)

