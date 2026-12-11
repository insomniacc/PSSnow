---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCOrderGuideItem.md
schema: 2.0.0
---

# Get-SNOWSCOrderGuideItem

## SYNOPSIS
Retrieves the catalog items an order guide will order

## SYNTAX

```
Get-SNOWSCOrderGuideItem [-Sys_ID] <String> [[-Properties] <Hashtable>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Submits the order guide variables and returns the catalog items (with their variables) that the order guide rules select.
The items can then be ordered with Invoke-SNOWSCOrderGuide.

## EXAMPLES

### EXAMPLE 1
```powershell
$Items = Get-SNOWSCOrderGuideItem -Sys_ID "6690750f4f7b4200086eeed18110c761" -Properties @{ position = "developer" }
$Items | Select-Object sys_id, name
Returns the items the 'New employee hire' order guide would order for a developer
```

## PARAMETERS

### -Sys_ID
The sys_id of the order guide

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

### -Properties
Order guide variables (name/value pairs)

```yaml
Type: System.Collections.Hashtable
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

PSCustomObject. The catalog items selected by the order guide.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCOrderGuideItem](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCOrderGuideItem)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

