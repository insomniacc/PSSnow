---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWPagination.md
schema: 2.0.0
---

# Set-SNOWPagination

## SYNOPSIS
Sets the page size used for paginated calls in the current session.

## SYNTAX

```
Set-SNOWPagination [-Limit] <Int32> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Applies module scope pagination for PSSnow.
This controls how many records are requested per call when commands automatically paginate (default 1000).

## EXAMPLES

### EXAMPLE 1
```powershell
Set-SNOWPagination -Limit 2000
Any pagination after this command will be set to 2000 until the session ends or the pagination is changed again.
```

## PARAMETERS

### -Limit
Records per page.
SNOW applies a maximum of 10000 by default.

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: 0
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

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWPagination](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWPagination)

