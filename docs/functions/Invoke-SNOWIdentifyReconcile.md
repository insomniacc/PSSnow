---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Invoke-SNOWIdentifyReconcile.md
schema: 2.0.0
---

# Invoke-SNOWIdentifyReconcile

## SYNOPSIS
Inserts or updates CIs using the Identification and Reconciliation engine (IRE)

## SYNTAX

```
Invoke-SNOWIdentifyReconcile [-DataSource] <String> [-Items] <Hashtable[]> [[-Relations] <Hashtable[]>]
 [[-ReferenceItems] <Hashtable[]>] [-Simulate] [-PartialPayloads] [-PartialCommits] [-DeduplicatePayloads]
 [-GenerateSummary] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Sends a payload of CIs (and optionally relations) to the Identification and Reconciliation API, which applies identification and reconciliation rules to avoid duplicate CIs and only accept data from authorized sources.
-Simulate returns the operations that would be performed (insert/update) without committing any changes.
Any of the enhanced options (-PartialPayloads, -PartialCommits, -DeduplicatePayloads, -GenerateSummary) use the enhanced endpoint.

## EXAMPLES

### EXAMPLE 1
```powershell
$Items = @(
    @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123"; ram = "16384" } }
)
Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Simulate
Shows whether the server would be inserted or updated, without committing any changes
```

### EXAMPLE 2
```powershell
$Items = @(
    @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123" } }
    @{ className = "cmdb_ci_app_server_tomcat"; values = @{ name = "tomcat@lnx01"; install_directory = "/opt/tomcat"; tcp_port = "8080" } }
)
$Relations = @( @{ parent = 1; child = 0; type = "Runs on::Runs" } )
(Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Relations $Relations).items | Select-Object className, operation, sysId
Inserts or updates a server and the application server that runs on it
```

## PARAMETERS

### -DataSource
Source of the data, must be a valid choice for the discovery_source field (e.g ServiceNow).
Payloads without a valid source are stored as incomplete payloads.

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

### -Items
The CIs, each with a className and values (and optionally internal_id, lookup, related, sys_object_source_info, settings)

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

### -Relations
Relations between items, each with parent/child (item indexes) or parent_id/child_id (internal_ids) and a type (cmdb_rel_type name, e.g Runs on::Runs)

```yaml
Type: System.Collections.Hashtable[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ReferenceItems
Reference fields between items, each with referenced, referencedBy (internal_ids) and referenceField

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

### -Simulate
Returns the operations that would be performed without committing any changes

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

### -PartialPayloads
Enhanced option: allows payloads that do not meet identification rules to be stored as partial payloads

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

### -PartialCommits
Enhanced option: commits the items that can be processed even if others in the payload fail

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

### -DeduplicatePayloads
Enhanced option: removes duplicate items within the payload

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

### -GenerateSummary
Enhanced option: adds a summary of the operations performed per class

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

PSCustomObject. The result for each item (className, operation, sysId, errors...) and relation.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWIdentifyReconcile](https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWIdentifyReconcile)

[https://docs.servicenow.com/csh?topicname=c_IdentifyReconcileAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_IdentifyReconcileAPI.html&version=latest)

