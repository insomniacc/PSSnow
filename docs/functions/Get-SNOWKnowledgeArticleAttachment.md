---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWKnowledgeArticleAttachment.md
schema: 2.0.0
---

# Get-SNOWKnowledgeArticleAttachment

## SYNOPSIS
Downloads an attachment of a knowledge article

## SYNTAX

```
Get-SNOWKnowledgeArticleAttachment [-Article] <String> [-Sys_ID] <String> [[-OutFile] <String>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Downloads a knowledge article attachment using the Knowledge Management API, as a byte array or saved to a file with -OutFile.
The attachments of an article are listed in the 'attachments' property of Get-SNOWKnowledgeArticle -Article.

## EXAMPLES

### EXAMPLE 1
```powershell
$Article = Get-SNOWKnowledgeArticle -Article "KB0010001"
$Article.attachments | Get-SNOWKnowledgeArticleAttachment -Article $Article.sys_id -OutFile { "C:\temp\$($_.file_name)" }
Saves all attachments of an article
```

## PARAMETERS

### -Article
The sys_id of the knowledge article

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the attachment

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 2
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -OutFile
Saves the attachment to this file path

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

Byte[]. The file content, or a FileInfo with -OutFile.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticleAttachment](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticleAttachment)

[https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest](https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest)

