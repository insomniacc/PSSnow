---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Invoke-SNOWSCRecordProducer.md
schema: 2.0.0
---

# Invoke-SNOWSCRecordProducer

## SYNOPSIS
Submits a record producer

## SYNTAX

```
Invoke-SNOWSCRecordProducer [-Sys_ID] <String> [[-Properties] <Hashtable>] [[-View] <String>] [-PassThru]
 [-ProgressAction <ActionPreference>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## DESCRIPTION
Submits a record producer with the supplied variables, creating the record defined by the producer (e.g an incident).

## EXAMPLES

### EXAMPLE 1
```powershell
Invoke-SNOWSCRecordProducer -Sys_ID "3f1dd0320a0a0b99000a53f7604a2ef9" -Properties @{urgency="2";comments="Printer offline"} -PassThru
Submits the record producer and returns the created record details
```

## PARAMETERS

### -Sys_ID
The sys_id of the record producer

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -Properties
Record producer variables (name/value pairs)

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -View
UI view for which to render the data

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

### -PassThru
Returns the created record details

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

PSCustomObject. The created record's number, sys_id and table (-PassThru only).
## NOTES
While using this function it is possible to bypass any validation that may be present on the web form.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCRecordProducer](https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCRecordProducer)

[https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest)

