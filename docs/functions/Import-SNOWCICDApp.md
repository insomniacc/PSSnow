---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Import-SNOWCICDApp.md
schema: 2.0.0
---

# Import-SNOWCICDApp

## SYNOPSIS
Imports an application from source control

## SYNTAX

```
Import-SNOWCICDApp [-RepoUrl] <String> [-Branch] <String> [-CredentialSysID] <String>
 [[-MidServerSysID] <String>] [[-AutoUpgradeBaseApp] <Boolean>] [-ProgressAction <ActionPreference>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Imports an application (or application customization) from a Git repository branch into the instance.
Requires a credential record (e.g basic_auth_credentials with a Git username and personal access token) that has read and write access to the repository.
Runs asynchronously, use Get-SNOWCICDProgress to track it.
Requires the sn_cicd.sys_ci_automation or admin role.

## EXAMPLES

### EXAMPLE 1
```powershell
$Credential = (Get-SNOWObject -Table basic_auth_credentials -Query "name=GitHub acme" -Fields sys_id).sys_id
Import-SNOWCICDApp -RepoUrl "https://github.com/acme/x_acme_app.git" -Branch "main" -CredentialSysID $Credential | Get-SNOWCICDProgress -Wait
Imports an application from a Git repository and waits for the import to finish
```

## PARAMETERS

### -RepoUrl
The URL of the Git repository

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

### -Branch
The branch to import from

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -CredentialSysID
The sys_id of the credential record (e.g basic_auth_credentials) for the repository, it needs read and write access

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

### -MidServerSysID
The sys_id of the MID server to use for source control operations

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -AutoUpgradeBaseApp
For application customizations, upgrades the base application if required (the instance default is true)

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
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

[https://github.com/insomniacc/PSSnow/wiki/Import-SNOWCICDApp](https://github.com/insomniacc/PSSnow/wiki/Import-SNOWCICDApp)

[https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cicd-api.html&version=latest)

