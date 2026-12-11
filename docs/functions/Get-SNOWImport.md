---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWImport.md
schema: 2.0.0
---

# Get-SNOWImport

## SYNOPSIS
Retrieves an import set staging record and its transform result

## SYNTAX

```
Get-SNOWImport [-Table] <String> [-Sys_ID] <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Gets a record from an import set staging table along with the transformation result (target record, status and transform map)

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWImport -Table "u_moviesimport" -Sys_ID "c5d0e5a0db1310105d4e6a4a4b961921"
Returns the transform result for a staging record
```

## PARAMETERS

### -Table
The staging (import set) table name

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
The sys_id of the staging record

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

PSCustomObject. The import set, staging table and transform result/s.
## NOTES
Import set tables are cleaned up on a schedule, older records may no longer be available.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWImport](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWImport)

[https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest)

