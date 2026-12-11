---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWCMDBInstance.md
schema: 2.0.0
---

# Set-SNOWCMDBInstance

## SYNOPSIS
Updates a CMDB configuration item using the CMDB Instance API

## SYNTAX

```
Set-SNOWCMDBInstance [-ClassName] <String> [-Sys_ID] <String> [-Attributes] <Hashtable> [-Source] <String>
 [-Replace] [-PassThru] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Updates the attributes of a CI through identification and reconciliation.
Relations are not changed, see New-SNOWCMDBRelation and Remove-SNOWCMDBRelation.
By default only the attributes provided are updated (PATCH), -Replace uses a full update (PUT).

## EXAMPLES

### EXAMPLE 1
```powershell
Set-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -Attributes @{ram="16384"}
Updates the ram attribute of the specified CI
```

## PARAMETERS

### -ClassName
The CMDB class, e.g cmdb_ci_linux_server

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: sys_class_name

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the CI

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 2
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Attributes
CI field names and values to update

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: True
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Source
Discovery source, must be a valid choice for the discovery_source field (e.g ServiceNow)

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Replace
Uses a full update (PUT) rather than a partial update (PATCH)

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

### -PassThru
Returns the updated CI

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

PSCustomObject. The updated CI with its attributes and relations (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWCMDBInstance](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWCMDBInstance)

[https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest)

