---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Start-SNOWCICDTestSuite.md
schema: 2.0.0
---

# Start-SNOWCICDTestSuite

## SYNOPSIS
Runs an automated test suite

## SYNTAX

### Name (Default)
```
Start-SNOWCICDTestSuite -Name <String> [-Browser <String>] [-BrowserVersion <String>] [-OSName <String>]
 [-OSVersion <String>] [-PerformanceRun] [-RunInCloud] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

### SysID
```
Start-SNOWCICDTestSuite -Sys_ID <String> [-Browser <String>] [-BrowserVersion <String>] [-OSName <String>]
 [-OSVersion <String>] [-PerformanceRun] [-RunInCloud] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Starts an Automated Test Framework (ATF) test suite.
Test suites with UI steps need a matching scheduled client test runner (or -RunInCloud).
Runs asynchronously, use Get-SNOWCICDProgress to track it and Get-SNOWCICDTestSuiteResult for the results.
Requires the sn_cicd.sys_ci_automation or admin role, and the sn_atf.schedule.enabled property set to true.

## EXAMPLES

### EXAMPLE 1
```powershell
Start-SNOWCICDTestSuite -Name "Smoke tests" | Get-SNOWCICDProgress -Wait -TimeoutSeconds 1800 | Get-SNOWCICDTestSuiteResult
Runs a test suite, waits for it to finish and returns the results
```

### EXAMPLE 2
```powershell
Start-SNOWCICDTestSuite -Sys_ID "8fe0d9e61b5e1010e2ad6283cc4bcb11" -Browser chrome -RunInCloud
Runs a test suite in Chrome using the cloud runner
```

## PARAMETERS

### -Name
The name of the test suite

```yaml
Type: System.String
Parameter Sets: Name
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of the test suite (sys_atf_test_suite)

```yaml
Type: System.String
Parameter Sets: SysID
Aliases: SysID

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Browser
The browser to run UI steps in, defaults to any

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -BrowserVersion
The starting browser version, e.g 9 matches 9.x.x.x

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -OSName
The operating system of the client test runner

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -OSVersion
The starting operating system version

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PerformanceRun
Runs the suite as a performance test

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

### -RunInCloud
Runs the suite with the cloud runner rather than a manual client test runner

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

PSCustomObject. The CI/CD progress details, including a link to the results.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDTestSuite](https://github.com/insomniacc/PSSnow/wiki/Start-SNOWCICDTestSuite)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

