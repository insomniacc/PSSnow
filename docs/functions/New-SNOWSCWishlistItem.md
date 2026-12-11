---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWSCWishlistItem.md
schema: 2.0.0
---

# New-SNOWSCWishlistItem

## SYNOPSIS
Adds a catalog item to the wishlist of the current user

## SYNTAX

```
New-SNOWSCWishlistItem [-Sys_ID] <String> [[-Properties] <Hashtable>] [[-Quantity] <Int32>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Adds a catalog item, with its variables, to the current user's service catalog wishlist.

## EXAMPLES

### EXAMPLE 1
```powershell
New-SNOWSCWishlistItem -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -Properties @{business_purpose = "Spare"}
Adds the catalog item to the wishlist
```

## PARAMETERS

### -Sys_ID
The sys_id of the catalog item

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
Catalog item variables (name/value pairs)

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

### -Quantity
Quantity

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: 1
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the wishlist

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

PSCustomObject. The wishlist (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCWishlistItem](https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCWishlistItem)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

