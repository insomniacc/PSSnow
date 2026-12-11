---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWCMDBInstance.md
schema: 2.0.0
---

# New-SNOWCMDBInstance

## SYNOPSIS
Creates a CMDB configuration item using the CMDB Instance API

## SYNTAX

```
New-SNOWCMDBInstance [-ClassName] <String> [-Attributes] <Hashtable> [-Source] <String>
 [[-InboundRelations] <Hashtable[]>] [[-OutboundRelations] <Hashtable[]>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Creates a CI in the specified CMDB class through identification and reconciliation, optionally with inbound/outbound relations.

## EXAMPLES

### EXAMPLE 1
```powershell
New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx01";ip_address="10.0.0.1"} -PassThru
Creates a new linux server CI
```

### EXAMPLE 2
```powershell
";type="<cmdb_rel_type sys_id>"}
New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx02"} -OutboundRelations $Relation
Creates a new linux server CI with an outbound relation
```

## PARAMETERS

### -ClassName
The CMDB class, e.g cmdb_ci_linux_server

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Attributes
CI field names and values

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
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
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -InboundRelations
Relations to create, each with a 'target' (CI sys_id) and 'type' (cmdb_rel_type sys_id)

```yaml
Type: System.Collections.Hashtable[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -OutboundRelations
Relations to create, each with a 'target' (CI sys_id) and 'type' (cmdb_rel_type sys_id)

```yaml
Type: System.Collections.Hashtable[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the created CI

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

PSCustomObject. The created CI with its attributes and relations (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBInstance](https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBInstance)

[https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest)

