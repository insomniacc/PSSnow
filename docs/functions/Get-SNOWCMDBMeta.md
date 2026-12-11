---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWCMDBMeta.md
schema: 2.0.0
---

# Get-SNOWCMDBMeta

## SYNOPSIS
Retrieves the metadata for a CMDB class

## SYNTAX

```
Get-SNOWCMDBMeta [-ClassName] <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the metadata for a CMDB class using the CMDB Meta API, including its attributes, parent class, identification rules and relationship rules.

## EXAMPLES

### EXAMPLE 1
```powershell
(Get-SNOWCMDBMeta -ClassName "cmdb_ci_linux_server").attributes | Select-Object element, label, type
Lists the attributes of the linux server class, e.g to build payloads for New-SNOWCMDBInstance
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

PSCustomObject. The class metadata.
## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBMeta](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBMeta)

[https://docs.servicenow.com/csh?topicname=cmdb-meta-api.html&version=latest](https://docs.servicenow.com/csh?topicname=cmdb-meta-api.html&version=latest)

