---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWSCOrder.md
schema: 2.0.0
---

# New-SNOWSCOrder

## SYNOPSIS
Orders a service catalog item

## SYNTAX

```
New-SNOWSCOrder [-Sys_ID] <String> [[-Properties] <Hashtable>] [[-Quantity] <Int32>] [[-RequestedFor] <String>]
 [[-AlsoRequestFor] <Array>] [-PassThru] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Orders a catalog item directly (order now), bypassing the cart.
Returns the request number and sys_id with -PassThru.

## EXAMPLES

### EXAMPLE 1
```powershell
New-SNOWSCOrder -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -Properties @{business_purpose="New starter"} -PassThru
Orders a single catalog item and returns the request details
```

## PARAMETERS

### -Sys_ID
The sys_id for the catalog item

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
Quantity to order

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

### -RequestedFor
The sys_id of the user the item is requested for

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -AlsoRequestFor
An array of sys_id's to order the item for.
If the associated item does not have the requested_for variable set, the request is rejected.

```yaml
Type: System.Array
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the request details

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

PSCustomObject. The created request (-PassThru only).
## NOTES
While using this function it is possible to bypass any validation that may be present on the web form.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCOrder](https://github.com/insomniacc/PSSnow/wiki/New-SNOWSCOrder)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

