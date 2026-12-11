---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCICDBatchResult.md
schema: 2.0.0
---

# Get-SNOWCICDBatchResult

## SYNOPSIS
Retrieves the results of a batch install

## SYNTAX

### ID (Default)
```
Get-SNOWCICDBatchResult -ID <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Links
```
Get-SNOWCICDBatchResult -Links <PSObject> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the batch plan and the state of each package in a batch install, using the results id (links.results.id) from the batch install or progress response.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
(Get-SNOWCICDBatchResult -ID "a4fae8911bdc00103d374087bc4bcbbd").batch_items | Select-Object name, version, state, status_message
Returns the state of each package in the batch
```

### EXAMPLE 2
```powershell
$Batch | Get-SNOWCICDProgress -Wait | Get-SNOWCICDBatchResult
Waits for a batch install to finish and returns the results
```

## PARAMETERS

### -ID
The results id (links.results.id) returned by Install-SNOWCICDBatch

```yaml
Type: System.String
Parameter Sets: ID
Aliases: result_id

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Links
The links of a batch install or progress response, used when piping

```yaml
Type: System.Management.Automation.PSObject
Parameter Sets: Links
Aliases:

Required: True
Position: Named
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

PSCustomObject. The batch_plan and batch_items.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDBatchResult](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDBatchResult)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

