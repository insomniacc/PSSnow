---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Invoke-SNOWSCOrderGuide.md
schema: 2.0.0
---

# Invoke-SNOWSCOrderGuide

## SYNOPSIS
Adds the items of an order guide to the cart

## SYNTAX

```
Invoke-SNOWSCOrderGuide [-Sys_ID] <String> [-Items] <Hashtable[]> [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Checks out an order guide: the items it selected are added to the cart, use Invoke-SNOWSCCart -SubmitOrder to create the request.
Call Get-SNOWSCOrderGuideItem first (it records the order guide's selection in the cart), and send every item it returned, with any mandatory variables filled in.
Otherwise ServiceNow returns "All required items not sent" or "Mandatory variables are required".

## EXAMPLES

### EXAMPLE 1
```powershell
$Guide = "6690750f4f7b4200086eeed18110c761"
$GuideItems = Get-SNOWSCOrderGuideItem -Sys_ID $Guide -Properties @{ hiring_manager = "62826bf03710200044e0bfc8bcbe5df1"; remote = "false"; standard_package = "true" }
$GuideItems | Select-Object name, @{ n = 'mandatory'; e = { ($_.variables | Where-Object mandatory).name } }
Lists the items the order guide selects, and the mandatory variables of each
```

### EXAMPLE 2
```powershell
$Items = $GuideItems | ForEach-Object {
    $Variables = @{}
    if($_.name -eq "New Email Account"){ $Variables.new_email = "bruce.wayne@example.com" }
    @{ sys_id = $_.sys_id; sysparm_quantity = 1; variables = $Variables }
}
Invoke-SNOWSCOrderGuide -Sys_ID $Guide -Items $Items
Invoke-SNOWSCCart -SubmitOrder -PassThru
Adds every item the order guide selected to the cart, with the mandatory variable filled in, then submits the order and returns the request number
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

### -Items
The items to order, each with a sys_id and optionally sysparm_quantity (default 1) and variables

```yaml
Type: System.Collections.Hashtable[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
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

PSCustomObject. The cart (-PassThru only). As with Get-SNOWSCCart, the items property combines the items of every recurring frequency group.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCOrderGuide](https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCOrderGuide)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

