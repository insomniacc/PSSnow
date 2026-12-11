---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Receive-SNOWCICDUpdateSet.md
schema: 2.0.0
---

# Receive-SNOWCICDUpdateSet

## SYNOPSIS
Retrieves an update set from a remote instance

## SYNTAX

```
Receive-SNOWCICDUpdateSet [-Sys_ID] <String> [[-SourceSysID] <String>] [[-SourceInstanceID] <String>]
 [-AutoPreview] [-CleanupRetrieved] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## DESCRIPTION
Retrieves a completed update set from a source instance into this instance's retrieved update sets, ready to preview and commit.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation role and the CICD REST API plugin (com.glide.continuousdelivery).

## EXAMPLES

### EXAMPLE 1
```powershell
Receive-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae" -SourceSysID "4bc2a2a59d811e10f877036c70ae59c5" -AutoPreview | Get-SNOWCICDProgress -Wait
Retrieves an update set from the remote instance, previews it and waits for it to finish
```

## PARAMETERS

### -Sys_ID
The sys_id of the update set (sys_update_set) on the source instance

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID, update_set_id

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -SourceSysID
The sys_id of the remote instance record (sys_update_set_source) to retrieve from

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -SourceInstanceID
The instance id of the remote instance to retrieve from

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -AutoPreview
Previews the update set once it has been retrieved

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

### -CleanupRetrieved
Removes an existing retrieved copy of the update set first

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

PSCustomObject. The CI/CD progress details.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Receive-SNOWCICDUpdateSet](https://github.com/insomniacc/PSSnow/wiki/Receive-SNOWCICDUpdateSet)

[https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-update-set-api.html&version=latest)

