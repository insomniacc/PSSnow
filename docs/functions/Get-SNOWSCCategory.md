---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCCategory.md
schema: 2.0.0
---

# Get-SNOWSCCategory

## SYNOPSIS
Retrieves service catalog categories

## SYNTAX

### Catalog (Default)
```
Get-SNOWSCCategory -Catalog <String> [-TopLevelOnly] [-Limit <Int32>] [-Offset <Int32>] [-View <String>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Category
```
Get-SNOWSCCategory -Category <String> [-View <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns the categories of a catalog, or a specific category, using the Service Catalog API

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCCatalog -Text "Service Catalog" | Get-SNOWSCCategory -TopLevelOnly
Returns the top level categories in the 'Service Catalog' catalog
```

### EXAMPLE 2
```powershell
Get-SNOWSCCategory -Category "d258b953c611227a0146101fb1be7c31"
Returns a specific category
```

## PARAMETERS

### -Category
The sys_id of a category

```yaml
Type: System.String
Parameter Sets: Category
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Catalog
The sys_id of the catalog to list categories for

```yaml
Type: System.String
Parameter Sets: Catalog
Aliases: sys_id, SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -TopLevelOnly
Only return top level categories

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Catalog
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of categories to return

```yaml
Type: System.Int32
Parameter Sets: Catalog
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of categories to skip

```yaml
Type: System.Int32
Parameter Sets: Catalog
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

PSCustomObject. The category record/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCategory](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCategory)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

