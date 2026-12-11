---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Set-SNOWAuth.md
schema: 2.0.0
---

# Set-SNOWAuth

## SYNOPSIS
Sets ServiceNow authentication in the current session.

## SYNTAX

### Basic (Default)
```
Set-SNOWAuth -Instance <String> -Credential <PSCredential> [-ProxyURI <String>]
 [-ProxyCredential <PSCredential>] [-HandleRatelimiting] [-WebCallTimeoutSeconds <Int32>] [-MaxRetries <Int32>]
 [-BypassDefaultProxy] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### OAuthClientCredentials
```
Set-SNOWAuth -Instance <String> -ClientID <String> -ClientSecret <SecureString> [-ProxyURI <String>]
 [-ProxyCredential <PSCredential>] [-HandleRatelimiting] [-WebCallTimeoutSeconds <Int32>] [-MaxRetries <Int32>]
 [-BypassDefaultProxy] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### OAuth
```
Set-SNOWAuth -Instance <String> -Credential <PSCredential> -ClientID <String> -ClientSecret <SecureString>
 [-ProxyURI <String>] [-ProxyCredential <PSCredential>] [-HandleRatelimiting] [-WebCallTimeoutSeconds <Int32>]
 [-MaxRetries <Int32>] [-BypassDefaultProxy] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### GetSNOWAuth
```
Set-SNOWAuth -AuthObject <Object> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Applies module scope authentication for PSSnow.
OAuth client credentials (-ClientID and -ClientSecret without -Credential) is the recommended method.
The OAuth password grant is legacy (deprecated by OAuth 2.1) and basic authentication is not recommended outside of developer instances.
See https://github.com/insomniacc/PSSnow/wiki/Authentication for how to set up the instance.

## EXAMPLES

### EXAMPLE 1
```powershell
$ClientSecret = Read-Host -Prompt "Client secret" -AsSecureString
Set-SNOWAuth -Instance "InstanceName" -ClientID $ClientID -ClientSecret $ClientSecret
Recommended. Applies OAuth authentication using the client credentials grant, no user password is required and tokens are renewed automatically
```

### EXAMPLE 2
```powershell
Set-SNOWAuth -Instance "InstanceName" -ClientID $ClientID -ClientSecret (Get-Secret -Name PSSnowClientSecret)
Uses a client secret stored with Microsoft.PowerShell.SecretManagement, so it is not kept in the script
```

### EXAMPLE 3
```powershell
Set-SNOWAuth -Instance "itsm.company.com" -ClientID $ClientID -ClientSecret $ClientSecret
Authenticates to an instance using a custom domain (any host name or URL can be provided)
```

### EXAMPLE 4
```powershell
Set-SNOWAuth -Instance "InstanceName" -Credential (Get-Credential) -ClientID $ClientID -ClientSecret $ClientSecret
Legacy. Applies OAuth authentication using the password grant, tokens are refreshed automatically
```

### EXAMPLE 5
```powershell
Set-SNOWAuth -Instance "InstanceName" -Credential (Get-Credential)
Not recommended. Applies basic authentication, only use this for quick tests against a developer instance
```

## PARAMETERS

### -Instance
Instance name e.g dev123456, or the host name / URL of the instance e.g itsm.company.com

```yaml
Type: System.String
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Credential
Basic Auth, or the user for the OAuth password grant

```yaml
Type: System.Management.Automation.PSCredential
Parameter Sets: Basic, OAuth
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ClientID
OAuth ClientID

```yaml
Type: System.String
Parameter Sets: OAuthClientCredentials, OAuth
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ClientSecret
OAuth ClientSecret

```yaml
Type: System.Security.SecureString
Parameter Sets: OAuthClientCredentials, OAuth
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProxyURI
By default if this param is not used the system default proxy will be provided if configured.
URI should include the port if used.

```yaml
Type: System.String
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProxyCredential
Provide credentials if you do not want to use default auth for any existing proxy

```yaml
Type: System.Management.Automation.PSCredential
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -HandleRatelimiting
Servicenow rate limit policies are per hour, this will cause commands to sleep and wait until those rate limits are refreshed, instead of returning an error.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -WebCallTimeoutSeconds
Timeout for each web call in seconds.
Default is no specified timeout

```yaml
Type: System.Int32
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -MaxRetries
How many times to retry a call that failed with a transient error (502, 503, 504, timeouts or connection failures).
0 disables retries.

```yaml
Type: System.Int32
Parameter Sets: Basic, OAuthClientCredentials, OAuth
Aliases:

Required: False
Position: Named
Default value: 3
Accept pipeline input: False
Accept wildcard characters: False
```

### -AuthObject
An authentication object returned by Get-SNOWAuth

```yaml
Type: System.Object
Parameter Sets: GetSNOWAuth
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -BypassDefaultProxy
Only supported on PS Core.
5.1 users will need to add a bypass via device config.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: Basic, OAuthClientCredentials, OAuth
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

[https://github.com/insomniacc/PSSnow/blob/next/docs/UserGuide.MD#authentication](https://github.com/insomniacc/PSSnow/blob/next/docs/UserGuide.MD#authentication)

[https://github.com/insomniacc/PSSnow/wiki/Set-SNOWAuth](https://github.com/insomniacc/PSSnow/wiki/Set-SNOWAuth)

[https://docs.servicenow.com/csh?topicname=c_RESTAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_RESTAPI.html&version=latest)

