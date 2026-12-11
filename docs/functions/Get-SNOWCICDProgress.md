---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCICDProgress.md
schema: 2.0.0
---

# Get-SNOWCICDProgress

## SYNOPSIS
Retrieves the progress of an asynchronous CI/CD operation

## SYNTAX

### ID (Default)
```
Get-SNOWCICDProgress -ID <String> [-InstanceScan] [-Wait] [-TimeoutSeconds <Int32>] [-PollSeconds <Int32>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Links
```
Get-SNOWCICDProgress -Links <PSObject> [-InstanceScan] [-Wait] [-TimeoutSeconds <Int32>] [-PollSeconds <Int32>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
CI/CD operations (application installs, publishes, plugin activations, test suite runs, update set commits etc.) run asynchronously and return a progress id in links.progress.id.
This returns the progress record.
Status is 0 (Pending), 1 (Running), 2 (Successful), 3 (Failed) or 4 (Canceled).
-Wait polls until the operation has finished.
Use -InstanceScan for the progress of instance scans, which use their own result endpoint.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWCICDProgress -ID "a4fae8911bdc00103d374087bc4bcbbd"
Returns the current progress of the operation
```

### EXAMPLE 2
```powershell
Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.2" | Get-SNOWCICDProgress -Wait
Installs an application and waits for the installation to finish
```

### EXAMPLE 3
```powershell
Start-SNOWCICDInstanceScan -Full | Get-SNOWCICDProgress -InstanceScan -Wait -TimeoutSeconds 3600
Runs a full instance scan and waits for the result
```

## PARAMETERS

### -ID
The progress id (links.progress.id) returned by a CI/CD operation

```yaml
Type: System.String
Parameter Sets: ID
Aliases: progress_id

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Links
The links of a CI/CD response, used when piping the response of a CI/CD cmdlet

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

### -InstanceScan
Retrieves the result of an instance scan rather than a general CI/CD operation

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

### -Wait
Polls until the operation has finished (succeeded, failed or been canceled)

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

### -TimeoutSeconds
How long to wait for the operation with -Wait

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: 600
Accept pipeline input: False
Accept wildcard characters: False
```

### -PollSeconds
How often to poll the operation with -Wait

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: 5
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

PSCustomObject. The progress record, including links to the results.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDProgress](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDProgress)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

