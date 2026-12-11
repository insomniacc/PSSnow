---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCICDTestSuiteResult.md
schema: 2.0.0
---

# Get-SNOWCICDTestSuiteResult

## SYNOPSIS
Retrieves the results of an automated test suite run

## SYNTAX

### ID (Default)
```
Get-SNOWCICDTestSuiteResult -ID <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### Links
```
Get-SNOWCICDTestSuiteResult -Links <PSObject> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the results of a test suite run (status, duration and success, failure, skip and error counts, including child suites),
using the results id (links.results.id) from Start-SNOWCICDTestSuite or Get-SNOWCICDProgress.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWCICDTestSuiteResult -ID "2891389d1b1040103d374087bc4bcb09"
Returns the results of a test suite run
```

### EXAMPLE 2
```powershell
$Results = Start-SNOWCICDTestSuite -Name "Smoke tests" | Get-SNOWCICDProgress -Wait | Get-SNOWCICDTestSuiteResult
if($Results.rolledup_test_failure_count -gt 0){ throw "$($Results.rolledup_test_failure_count) tests failed" }
Fails a pipeline when any tests fail
```

## PARAMETERS

### -ID
The results id (links.results.id) of the test suite run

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
The links of a test suite run or progress response, used when piping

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

PSCustomObject. The test suite results.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDTestSuiteResult](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCICDTestSuiteResult)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

