---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWCMDBRelation.md
schema: 2.0.0
---

# New-SNOWCMDBRelation

## SYNOPSIS
Adds relations to a CMDB configuration item

## SYNTAX

```
New-SNOWCMDBRelation [-ClassName] <String> [-Sys_ID] <String> [-Source] <String>
 [[-InboundRelations] <Hashtable[]>] [[-OutboundRelations] <Hashtable[]>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Adds inbound and/or outbound relations to an existing CI using the CMDB Instance API

## EXAMPLES

### EXAMPLE 1
```powershell
";type="<cmdb_rel_type sys_id>"}
New-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -OutboundRelations $Relation
Adds an outbound relation to the specified CI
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
Returns the CI with its relations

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

PSCustomObject. The CI with its attributes and relations (-PassThru only).
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBRelation](https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBRelation)

[https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest)

