---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCWishlist.md
schema: 2.0.0
---

# Get-SNOWSCWishlist

## SYNOPSIS
Retrieves the wishlist of the current user

## SYNTAX

```
Get-SNOWSCWishlist [[-Cart_Item_ID] <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the items in the current user's service catalog wishlist, or a specific wishlist item.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCWishlist
Returns the current user's wishlist
```

## PARAMETERS

### -Cart_Item_ID
The cart_item_id of a specific wishlist item

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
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

PSCustomObject. The wishlist or wishlist item.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCWishlist](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCWishlist)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

