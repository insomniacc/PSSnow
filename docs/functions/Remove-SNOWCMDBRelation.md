---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Remove-SNOWCMDBRelation.md
schema: 2.0.0
---

# Remove-SNOWCMDBRelation

## SYNOPSIS
Removes a relation from a CMDB configuration item

## SYNTAX

```
Remove-SNOWCMDBRelation [-ClassName] <String> [-Sys_ID] <String> [-Relation_Sys_ID] <String>
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Deletes a relation (cmdb_rel_ci) from a CI using the CMDB Instance API

## EXAMPLES

### EXAMPLE 1
```powershell
"
Removes the relation from the specified CI after confirmation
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

### -Sys_ID
The sys_id of the CI

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Relation_Sys_ID
The sys_id of the relation (cmdb_rel_ci) to remove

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

## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWCMDBRelation](https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWCMDBRelation)

[https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest)

