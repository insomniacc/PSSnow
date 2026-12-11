---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWKnowledgeArticle.md
schema: 2.0.0
---

# Get-SNOWKnowledgeArticle

## SYNOPSIS
Searches and retrieves knowledge articles

## SYNTAX

### Search (Default)
```
Get-SNOWKnowledgeArticle [-Search <String>] [-Filter <String>] [-Fields <String[]>] [-KnowledgeBase <String[]>]
 [-Language <String[]>] [-Limit <Int32>] [-Offset <Int32>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

### Article
```
Get-SNOWKnowledgeArticle -Article <String> [-Fields <String[]>] [-Language <String[]>] [-UpdateView]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Featured
```
Get-SNOWKnowledgeArticle [-Featured] [-Fields <String[]>] [-KnowledgeBase <String[]>] [-Language <String[]>]
 [-Limit <Int32>] [-Offset <Int32>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### MostViewed
```
Get-SNOWKnowledgeArticle [-MostViewed] [-Fields <String[]>] [-KnowledgeBase <String[]>] [-Language <String[]>]
 [-Limit <Int32>] [-Offset <Int32>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Uses the Knowledge Management API to search articles, list featured or most viewed articles, or return a single article including its full content.
Requires the Knowledge API (sn_km_api) plugin.
Get-SNOWObject -Table kb_knowledge can be used to query the table directly.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWKnowledgeArticle -Search "vpn" -Filter "workflow_state=published" -Limit 5
Searches published articles for 'vpn'
```

### EXAMPLE 2
```powershell
(Get-SNOWKnowledgeArticle -Article "KB0010001").content
Returns the full HTML content of an article by number (or sys_id)
```

### EXAMPLE 3
```powershell
Get-SNOWKnowledgeArticle -Search "printer" -Limit 1 | Get-SNOWKnowledgeArticle
Searches for an article and returns its full content
```

### EXAMPLE 4
```powershell
Get-SNOWKnowledgeArticle -MostViewed -Limit 10
Returns the 10 most viewed articles
```

## PARAMETERS

### -Article
The number (e.g KB0010001) or sys_id of an article.
Search results can be piped in.

```yaml
Type: System.String
Parameter Sets: Article
Aliases: number, sys_id

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Search
Text to search for

```yaml
Type: System.String
Parameter Sets: Search
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Filter
An encoded query to filter the results, e.g workflow_state=published

```yaml
Type: System.String
Parameter Sets: Search
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Featured
Returns featured articles

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Featured
Aliases:

Required: True
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -MostViewed
Returns the most viewed articles

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: MostViewed
Aliases:

Required: True
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Fields
Additional kb_knowledge fields to return (in the 'fields' property)

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -KnowledgeBase
Only return articles from these knowledge bases (sys_ids)

```yaml
Type: System.String[]
Parameter Sets: Search, Featured, MostViewed
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Language
Two letter language code/s (ISO 639-1), or 'all'.
For a single article this only applies when -Article is a number.

```yaml
Type: System.String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of articles to return (ServiceNow default 30)

```yaml
Type: System.Int32
Parameter Sets: Search, Featured, MostViewed
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of articles to skip

```yaml
Type: System.Int32
Parameter Sets: Search, Featured, MostViewed
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -UpdateView
Increments the view count of the article

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Article
Aliases:

Required: False
Position: Named
Default value: False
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

PSCustomObject. The article/s. Searches return id, number, title, snippet etc, a single article also includes the full content (HTML, or a list of label/content sections for template based articles) and attachments.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticle](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticle)

[https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest](https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest)

