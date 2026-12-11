---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/New-SNOWImport.md
schema: 2.0.0
---

# New-SNOWImport

## SYNOPSIS
Sends new record/s to the import API

## SYNTAX

### Single (Default)
```
New-SNOWImport -Table <String> -Properties <Hashtable> [-AsBatchRequest] [-ProgressAction <ActionPreference>]
 [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Multiple
```
New-SNOWImport -Table <String> -Records <Hashtable[]> [-MultiImportSetID <String>] [-RunAfter <String>]
 [-AsBatchRequest] [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
The import API can be used to push data into staging tables with transform maps.
-Properties inserts a single record and runs the transform synchronously.
-Records inserts multiple records in a single call (insertMultiple), transforms run asynchronously by default.

## EXAMPLES

### EXAMPLE 1
```powershell
$Movies = import-csv -Path "C:\temp\movies.csv"
$Imports = ForEach($Movie in $Movies){
    $MovieProperties = @{
        u_title = $Movie."Movie Title"
        u_director = $Movie.Director
        u_actor = $Movie."Lead Actor"
        u_genre = $Movie.Genre
    }
    New-SNOWImport -table "u_moviesimport" -properties $MovieProperties
}
$Imports.result | Group-Object status | Select Count,Name
```

### EXAMPLE 2
```powershell
$Records = Import-Csv -Path "C:\temp\movies.csv" | ForEach-Object {
    @{ "Title" = $_."Movie Title"; "Director" = $_.Director }
}
New-SNOWImport -Table "u_moviesimport" -Records $Records
Inserts all records in a single call. Keys are column labels by default (configurable in sys_rest_insert_multiple).
```

## PARAMETERS

### -Table
The staging (import set) table name

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Properties
A single record as field name/value pairs

```yaml
Type: System.Collections.Hashtable
Parameter Sets: Single
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -Records
Multiple records to insert in one call (insertMultiple)

```yaml
Type: System.Collections.Hashtable[]
Parameter Sets: Multiple
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -MultiImportSetID
Adds the import to an existing Multi Import Set

```yaml
Type: System.String
Parameter Sets: Multiple
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -RunAfter
The sys_id of an import set that must complete before this one runs (asynchronous transforms only)

```yaml
Type: System.String
Parameter Sets: Multiple
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -AsBatchRequest
Returns the request for Invoke-SNOWBatch instead of making the call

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

## NOTES

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/New-SNOWImport](https://github.com/insomniacc/PSSnow/wiki/New-SNOWImport)

[https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest)

