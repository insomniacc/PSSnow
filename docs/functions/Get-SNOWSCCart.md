---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCCart.md
schema: 2.0.0
---

# Get-SNOWSCCart

## SYNOPSIS
Gets the current cart

## SYNTAX

```
Get-SNOWSCCart [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
returns the current cart properties

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCCart
returns the cart object, no parameters required.
```

### EXAMPLE 2
```powershell
(Get-SNOWSCCart).items | Select-Object item_name, quantity, cart_item_id
Lists every item in the cart. ServiceNow groups cart items by recurring frequency (e.g none, yearly), the items property combines them.
```

## PARAMETERS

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

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCart](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCCart)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

