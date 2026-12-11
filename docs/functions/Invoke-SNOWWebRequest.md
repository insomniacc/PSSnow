---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Invoke-SNOWWebRequest.md
schema: 2.0.0
---

# Invoke-SNOWWebRequest

## SYNOPSIS
A generic way to make rest calls to servicenow API's

## SYNTAX

```
Invoke-SNOWWebRequest [-URI] <String> [[-Method] <String>] [[-Headers] <Hashtable>] [[-Body] <Object>]
 [[-ContentType] <String>] [[-OutFile] <String>] [[-InFile] <String>] [[-TransferEncoding] <String>]
 [-PassThru] [[-WebCallTimeoutSeconds] <Int32>] [[-MaxRetries] <Int32>] [-UseRestMethod]
 [-SkipHeaderValidation] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
A wrapper for Invoke-WebRequest & RestMethod that leverages authentication set with Set-SNOWAuth, provides support for proxy auth and also handles rate limiting (if set with -HandleRateLimiting on Set-SNOWAuth).
Relative URIs are resolved against the instance set with Set-SNOWAuth.
Transient failures (502, 503, 504, and timeouts / connection failures for non POST requests) are retried with a backoff (see -MaxRetries on Set-SNOWAuth).
Error messages returned by ServiceNow are included in any errors.
A failed request writes a single non-terminating error (attributed to the PSSnow command that was called) and returns nothing, use -ErrorAction Stop to throw instead.

## EXAMPLES

### EXAMPLE 1
```powershell
$Response = Invoke-SNOWWebRequest -UseRestMethod -uri "api/now/v2/table/sys_user?sysparm_limit=1"
```

### EXAMPLE 2
```powershell
$Body = @{first_name="john";last_name="smith"} | ConvertTo-json
$Headers = @{"Content-Type"="application/json"}
$Response = Invoke-SNOWWebRequest -UseRestMethod -uri "api/now/v2/table/sys_user" -Method "POST" -Body $Body -Headers $Headers
```

## PARAMETERS

### -URI
An absolute URI or one relative to the instance, e.g api/now/v2/table/incident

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

### -Method
The HTTP method

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: Get
Accept pipeline input: False
Accept wildcard characters: False
```

### -Headers
Additional request headers (authentication is added automatically)

```yaml
Type: System.Collections.Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Body
The request body

```yaml
Type: System.Object
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ContentType
The content type of the request body

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -OutFile
Saves the response body to this file

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 6
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -InFile
Sends the content of this file as the request body

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 7
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -TransferEncoding
Transfer-encoding header value

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -PassThru
Returns the response when -OutFile is used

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

### -WebCallTimeoutSeconds
Overrides the timeout set with Set-SNOWAuth for this call

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 9
Default value: $Script:SNOWAuth.WebCallTimeoutSeconds
Accept pipeline input: False
Accept wildcard characters: False
```

### -MaxRetries
Overrides the retry count set with Set-SNOWAuth for this call

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 10
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -UseRestMethod
Uses Invoke-RestMethod (parsed response) instead of Invoke-WebRequest (raw response with headers)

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

### -SkipHeaderValidation
Adds headers without validation (PS Core only)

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

[https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWWebRequest](https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWWebRequest)

