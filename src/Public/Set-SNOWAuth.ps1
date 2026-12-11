function Set-SNOWAuth {
    <#
    .SYNOPSIS
        Sets ServiceNow authentication in the current session.
    .DESCRIPTION
        Applies module scope authentication for PSSnow.
        OAuth client credentials (-ClientID and -ClientSecret without -Credential) is the recommended method. The OAuth password grant is legacy (deprecated by OAuth 2.1) and basic authentication is not recommended outside of developer instances.
        See https://github.com/insomniacc/PSSnow/wiki/Authentication for how to set up the instance.
    .EXAMPLE
        $ClientSecret = Read-Host -Prompt "Client secret" -AsSecureString
        Set-SNOWAuth -Instance "InstanceName" -ClientID $ClientID -ClientSecret $ClientSecret
        Recommended. Applies OAuth authentication using the client credentials grant, no user password is required and tokens are renewed automatically
    .EXAMPLE
        Set-SNOWAuth -Instance "InstanceName" -ClientID $ClientID -ClientSecret (Get-Secret -Name PSSnowClientSecret)
        Uses a client secret stored with Microsoft.PowerShell.SecretManagement, so it is not kept in the script
    .EXAMPLE
        Set-SNOWAuth -Instance "itsm.company.com" -ClientID $ClientID -ClientSecret $ClientSecret
        Authenticates to an instance using a custom domain (any host name or URL can be provided)
    .EXAMPLE
        Set-SNOWAuth -Instance "InstanceName" -Credential (Get-Credential) -ClientID $ClientID -ClientSecret $ClientSecret
        Legacy. Applies OAuth authentication using the password grant, tokens are refreshed automatically
    .EXAMPLE
        Set-SNOWAuth -Instance "InstanceName" -Credential (Get-Credential)
        Not recommended. Applies basic authentication, only use this for quick tests against a developer instance
    .LINK
        https://github.com/insomniacc/PSSnow/blob/next/docs/UserGuide.MD#authentication
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWAuth
    .LINK
        https://docs.servicenow.com/csh?topicname=c_RESTAPI.html&version=latest
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [CmdletBinding(DefaultParameterSetName = 'Basic')]
    param (
        [Parameter(Mandatory, ParameterSetName = 'Basic')]
        [Parameter(Mandatory, ParameterSetName = 'OAuth')]
        [Parameter(Mandatory, ParameterSetName = 'OAuthClientCredentials')]
        [ValidateNotNullOrEmpty()]
        [string]
        #Instance name e.g dev123456, or the host name / URL of the instance e.g itsm.company.com
        $Instance,
        [Parameter(Mandatory, ParameterSetName = 'Basic')]
        [Parameter(Mandatory, ParameterSetName = 'OAuth')]
        [PSCredential]
        #Basic Auth, or the user for the OAuth password grant
        $Credential,
        [Parameter(Mandatory, ParameterSetName = 'OAuth')]
        [Parameter(Mandatory, ParameterSetName = 'OAuthClientCredentials')]
        [string]
        #OAuth ClientID
        $ClientID,
        [Parameter(Mandatory, ParameterSetName = 'OAuth')]
        [Parameter(Mandatory, ParameterSetName = 'OAuthClientCredentials')]
        [SecureString]
        #OAuth ClientSecret
        $ClientSecret,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        [string]
        #By default if this param is not used the system default proxy will be provided if configured. URI should include the port if used.
        $ProxyURI,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        [PSCredential]
        #Provide credentials if you do not want to use default auth for any existing proxy
        $ProxyCredential,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        #Servicenow rate limit policies are per hour, this will cause commands to sleep and wait until those rate limits are refreshed, instead of returning an error.
        [switch]
        $HandleRatelimiting,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        [int]
        #Timeout for each web call in seconds. Default is no specified timeout
        $WebCallTimeoutSeconds,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        [ValidateRange(0, 10)]
        [int]
        #How many times to retry a call that failed with a transient error (502, 503, 504, timeouts or connection failures). 0 disables retries.
        $MaxRetries = 3,
        [Parameter(Mandatory,ParameterSetName='GetSNOWAuth',ValueFromPipeline)]
        #An authentication object returned by Get-SNOWAuth
        $AuthObject,
        [Parameter(ParameterSetName = 'Basic')]
        [Parameter(ParameterSetName = 'OAuth')]
        [Parameter(ParameterSetName = 'OAuthClientCredentials')]
        [switch]
        #Only supported on PS Core. 5.1 users will need to add a bypass via device config.
        $BypassDefaultProxy
    )

    BEGIN {}

    PROCESS {
        if($AuthObject){
            $Script:SNOWAuth = $AuthObject
            return
        }

        if([String]::IsNullOrWhiteSpace($Instance)){
            Throw "Instance cannot be an empty string"
        }

        #? Accepts an instance name (dev123), a host name (dev123.service-now.com, itsm.company.com, host:port) or a URL
        $HostName = ($Instance -replace '^https?://').Split('/')[0]
        if($HostName -notmatch '[.:]'){
            $HostName = "$HostName.service-now.com"
        }
        $BaseURL = "https://$HostName"
        if($HostName -like "*.service-now.com"){
            $Instance = $HostName.Split('.')[0]
        }else{
            $Instance = $HostName
        }

        #? Proxy Support
        $Proxy = $null
        if($ProxyURI){
            $Proxy = $ProxyURI
        }elseif(-not $BypassDefaultProxy.IsPresent){
            #Use the system proxy for the instance itself, so any bypass list entries are honoured
            #GetProxy returns the destination itself when no proxy applies
            $SystemProxy = Get-SNOWSystemProxy
            if($SystemProxy -and -not $SystemProxy.IsBypassed([uri]$BaseURL)){
                $SystemProxyURI = $SystemProxy.GetProxy([uri]$BaseURL)
                if($SystemProxyURI -and $SystemProxyURI.Host -ne ([uri]$BaseURL).Host){
                    $Proxy = $SystemProxyURI
                }
            }
        }

        if($Proxy){
            $ProxyAuth = @{
                proxy = $Proxy
            }

            if($ProxyCredential){
                $ProxyAuth.ProxyCredential = $ProxyCredential
            }else{
                $ProxyAuth.ProxyUseDefaultCredentials = $true
            }
        }elseif($BypassDefaultProxy.IsPresent -and $PSVersionTable.PSEdition -eq "Desktop"){
            Write-Warning "The '-BypassDefaultProxy' switch is not supported on PS 5.1 (only PS Core). For more information on how to bypass please see: https://github.com/insomniacc/PSSnow/wiki/Authentication#bypassing-a-proxy-on-51"
            $ProxyAuth = @{}
        }elseif($BypassDefaultProxy.IsPresent){
            $ProxyAuth = @{NoProxy = $true}
        }else{
            $ProxyAuth = @{}
        }

        #? Aliveness/Hibernation check for developer instances only, production instances may block stats.do
        if($HostName -match '^dev\d+\.service-now\.com$'){
            #? Isolated so a failed check is not added to the caller's -ErrorVariable
            $StatsCall = Invoke-SNOWIsolatedRequest -Parameters (@{ Uri = "$BaseURL/stats.do"; UseBasicParsing = $true } + $ProxyAuth) -Verbose:$false
            $Response = $StatsCall.Response
            if($StatsCall.Failed){
                Write-Verbose "Unable to check if the instance is hibernating: $($StatsCall.ErrorRecord.Exception.Message)"
            }
            if($Response -and $Response.content -like "*Instance Hibernating page*"){
                Throw "This servicenow instance is hibernating. Please wake the instance up and use $($PSCmdlet.MyInvocation.MyCommand.Name) again."
            }
        }

        $NewAuth = @{
            Instance                = $Instance
            BaseURL                 = $BaseURL
            ProxyAuth               = $ProxyAuth
            HandleRatelimiting      = $HandleRatelimiting.IsPresent
            WebCallTimeoutSeconds   = $WebCallTimeoutSeconds
            MaxRetries              = $MaxRetries
        }

        if($PsCmdlet.ParameterSetName -eq 'Basic'){
            $NewAuth.Type = "basic"
            $NewAuth.Credential = $Credential
            $script:SNOWAuth = $NewAuth
        }else{
            #? The token is requested by Assert-SNOWAuth (password grant with -Credential, otherwise client credentials grant)
            $NewAuth.Type = "oauth"
            $NewAuth.ClientID = $ClientID
            $NewAuth.ClientSecret = $ClientSecret
            $NewAuth.Credential = $Credential
            $NewAuth.Expires = $null

            $PreviousAuth = $script:SNOWAuth
            $script:SNOWAuth = $NewAuth
            try{
                Assert-SNOWAuth
            }catch{
                $script:SNOWAuth = $PreviousAuth
                Throw $_.Exception.Message
            }
        }
        Write-Verbose "Servicenow $($PsCmdlet.ParameterSetName) authentication has been set for $BaseURL"
    }

    END{}
}
