---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWAttachment.md
schema: 2.0.0
---

# Get-SNOWAttachment

## SYNOPSIS
Gets attachments from servicenow.

## SYNTAX

### Attachment
```
Get-SNOWAttachment -Sys_ID <String> [-PassThru] [-OutputDestination <String>] [-OutputFilename <String>]
 [-Force] [-DisregardSourceTable] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

### SNOWObject
```
Get-SNOWAttachment -SNOWObject <PSObject> [-Offset <Int32>] [-Limit <Int32>] [-PassThru]
 [-OutputDestination <String>] [-OutputFilename <String>] [-Force] [-PaginationAmount <Int32>]
 [-DisregardSourceTable] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Query
```
Get-SNOWAttachment -Query <String> [-Offset <Int32>] [-Limit <Int32>] [-PassThru] [-OutputDestination <String>]
 [-OutputFilename <String>] [-Force] [-PaginationAmount <Int32>] [-DisregardSourceTable]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Retrieves attachment records or binary data from either a direct lookup, parent object or query.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304
Provide the sys_id of an attachment to look it up directly
```

### EXAMPLE 2
```powershell
Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru
Downloads and returns the attachment content in the 'content' property. Text, JSON and XML files are returned as text, anything else as a byte array.
```

### EXAMPLE 3
```powershell
$Attachment = Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru
[System.IO.File]::WriteAllBytes("C:\temp\$($Attachment.file_name)", $Attachment.content)
Saves binary content returned with -PassThru
```

### EXAMPLE 4
```powershell
Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru -OutputDestination "c:\temp"
Downloads and saves the attachment into the specified destination folder with the original filename
```

### EXAMPLE 5
```powershell
Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru -OutputDestination "c:\temp" -OutputFilename "NewFilename.jpg"
Downloads and saves the attachment into the specified destination with a different filename.
```

### EXAMPLE 6
```powershell
Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWAttachment -PassThru -OutputDestination "c:\temp"
Pipe any Get-SNOW* table command to get all the associated attachments and save them into the output destination
```

### EXAMPLE 7
```powershell
Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWAttachment
Pipe any Get-SNOW* table command to get all the associated attachment records
```

## PARAMETERS

### -Sys_ID
The sys_id of an attachment record

```yaml
Type: System.String
Parameter Sets: Attachment
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -SNOWObject
Any record with a sys_id (e.g from a Get-SNOW* command).
Returns its attachments, or the attachment itself if an attachment record is piped

```yaml
Type: System.Management.Automation.PSObject
Parameter Sets: SNOWObject
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -Query
Can be copied directly from the snow web gui

```yaml
Type: System.String
Parameter Sets: Query
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip

```yaml
Type: System.Int32
Parameter Sets: SNOWObject, Query
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of attachment records to return

```yaml
Type: System.Int32
Parameter Sets: SNOWObject, Query
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Downloads the attachment content.
Text, JSON and XML content is returned as text, anything else as a byte array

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

### -OutputDestination
Folder to save attachments to (implies -PassThru)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -OutputFilename
File name to save the attachment as (defaults to the original file name)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Force
Creates the destination folder if needed and overwrites existing files without prompting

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

### -PaginationAmount
Records per page when paginating

```yaml
Type: System.Int32
Parameter Sets: SNOWObject, Query
Aliases:

Required: False
Position: Named
Default value: 50
Accept pipeline input: False
Accept wildcard characters: False
```

### -DisregardSourceTable
Matches attachments on the parent sys_id only, ignoring the table name of the piped object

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

## NOTES
System limitations on uploaded files, such as maximum file size and allowed attachment types are configured within ServiceNow.
Default max file size is 1024MB.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachment](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachment)

[https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest)

