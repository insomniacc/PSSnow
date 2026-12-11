---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCCatalog.md
schema: 2.0.0
---

# Get-SNOWSCCatalog

## SYNOPSIS
Retrieves service catalogs

## SYNTAX

### List (Default)
```
Get-SNOWSCCatalog [-Text <String>] [-Limit <Int32>] [-View <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

### Catalog
```
Get-SNOWSCCatalog -Sys_ID <String> [-View <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns a list of catalogs, or a specific catalog, using the Service Catalog API

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCCatalog -Text "Service"
Returns all catalogs containing the text 'Service'
```

### EXAMPLE 2
```powershell
Get-SNOWSCCatalog -Sys_ID "e0d08b13c3330100c8b837659bba8fb4"
Returns a specific catalog
```

## PARAMETERS

### -Sys_ID
The sys_id of a catalog

```yaml
Type: System.String
Parameter Sets: Catalog
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Text
Text to search for in catalog titles

```yaml
Type: System.String
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of catalogs to return

```yaml
Type: System.Int32
Parameter Sets: List
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -View
UI view for which to render the data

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

PSCustomObject. The catalog record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalog](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalog)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

