---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Rename-SNOWAttachment.md
schema: 2.0.0
---

# Rename-SNOWAttachment

## SYNOPSIS
Renames an attachment

## SYNTAX

```
Rename-SNOWAttachment [-Sys_ID] <String> [-NewName] <String> [[-file_name] <String>]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Changes the file name of an attachment.

## EXAMPLES

### EXAMPLE 1
```powershell
Rename-SNOWAttachment -Sys_ID "a3af695b0a0006871b657c200acf62e0" -NewName "invoice-2026-11.pdf"
Renames an attachment
```

### EXAMPLE 2
```powershell
Get-SNOWIncident -number "INC0010001" | Get-SNOWAttachment | Where-Object file_name -eq "image.png" | Rename-SNOWAttachment -NewName "screenshot.png"
Renames an attachment on an incident
```

## PARAMETERS

### -Sys_ID
The sys_id of the attachment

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

### -NewName
The new file name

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

### -file_name
Used for confirmation messages when piping attachment records

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: True (ByPropertyName)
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

[https://github.com/insomniacc/PSSnow/wiki/Rename-SNOWAttachment](https://github.com/insomniacc/PSSnow/wiki/Rename-SNOWAttachment)

[https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest)

