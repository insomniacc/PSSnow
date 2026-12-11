---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCCatalogItem.md
schema: 2.0.0
---

# Get-SNOWSCCatalogItem

## SYNOPSIS
Retrieves service catalog items, including their variables

## SYNTAX

### List (Default)
```
Get-SNOWSCCatalogItem [-Text <String>] [-Catalog <String>] [-Category <String>] [-Type <String>]
 [-Limit <Int32>] [-Offset <Int32>] [-View <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Item
```
Get-SNOWSCCatalogItem -Sys_ID <String> [-View <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Returns a list of catalog items, or the full detail of a specific item (variables, ui policies, pricing etc.), using the Service Catalog API.
Get-SNOWSCItem can be used to query the sc_cat_item table directly.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCCatalogItem -Text "laptop" -Limit 5
Returns up to 5 catalog items matching 'laptop'
```

### EXAMPLE 2
```powershell
(Get-SNOWSCCatalogItem -Sys_ID "060f3afa3731300054b6a3549dbe5d3e").variables | Select-Object name, label, mandatory
Returns the variables for a catalog item, useful for building -Properties for New-SNOWSCCartItem or New-SNOWSCOrder
```

## PARAMETERS

### -Sys_ID
The sys_id of a catalog item, returns its full detail including variables

```yaml
Type: System.String
Parameter Sets: Item
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Text
Text to search for in item names and descriptions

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

### -Catalog
The sys_id of a catalog to filter on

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

### -Category
The sys_id of a category to filter on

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

### -Type
Item type to filter on (ServiceNow ignores any other value and returns every item type)

```yaml
Type: System.String
Parameter Sets: List
Aliases:
Accepted values: record_producer, order_guide

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of items to return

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

### -Offset
Number of items to skip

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

PSCustomObject. The catalog item/s.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalogItem](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCatalogItem)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

