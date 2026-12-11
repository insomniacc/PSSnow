function Assert-SNOWAuth() {
    [CmdletBinding()]
    param (
        [Parameter()]
        [int]
        # Expressed in seconds
        $OauthExpiryBuffer = 180
    )

    if($null -eq $script:SNOWAuth){
        Throw "Please set ServiceNow authentication with Set-SNOWAuth"
    }

    #? Auth objects from older versions (or set manually) only contain the instance name
    if(-not $script:SNOWAuth.BaseURL){
        $script:SNOWAuth.BaseURL = "https://$($script:SNOWAuth.Instance).service-now.com"
    }

    if($script:SNOWAuth.Type -eq "OAuth" -and ($null -eq $script:SNOWAuth.Expires -or $script:SNOWAuth.Expires.AddSeconds(-$OauthExpiryBuffer) -le (Get-Date))){
        $ProxyAuth = if($script:SNOWAuth.ProxyAuth){ $script:SNOWAuth.ProxyAuth }else{ @{} }
        #? Same timeout as other calls (Invoke-SNOWWebRequest), so an unresponsive instance does not hang token requests
        $TimeoutSplat = @{}
        if($script:SNOWAuth.WebCallTimeoutSeconds -gt 0){
            $TimeoutParameters = if($PSVersionTable.PSVersion -ge [version]"7.4"){ 'ConnectionTimeoutSeconds','OperationTimeoutSeconds' }else{ 'TimeoutSec' }
            foreach($TimeoutParameter in $TimeoutParameters){
                $TimeoutSplat[$TimeoutParameter] = $script:SNOWAuth.WebCallTimeoutSeconds
            }
        }

        #? Use the refresh token if there is one, falling back to the original grant so an expired refresh token does not require Set-SNOWAuth to be run again
        $GrantTypes = @(
            if($script:SNOWAuth.Token.refresh_token){ 'refresh_token' }
            if($script:SNOWAuth.Credential){ 'password' }else{ 'client_credentials' }
        )

        $Token = $null
        foreach($GrantType in $GrantTypes){
            $Body = @{
                grant_type    = $GrantType
                client_id     = $script:SNOWAuth.ClientID
                client_secret = [System.Net.NetworkCredential]::new('', $script:SNOWAuth.ClientSecret).Password
            }
            switch($GrantType){
                'refresh_token' {
                    $Body.refresh_token = $script:SNOWAuth.Token.refresh_token
                }
                'password' {
                    $Body.username = $script:SNOWAuth.Credential.UserName
                    $Body.password = $script:SNOWAuth.Credential.GetNetworkCredential().Password
                }
            }

            #? Isolated so a failed grant that falls back to the next one is not added to the caller's -ErrorVariable
            $TokenParameters = @{ Method = 'POST'; Uri = "$($script:SNOWAuth.BaseURL)/oauth_token.do"; Body = $Body; UseBasicParsing = $true } + $ProxyAuth + $TimeoutSplat
            $TokenCall = Invoke-SNOWIsolatedRequest -UseRestMethod -Parameters $TokenParameters -Verbose:$false
            if(-not $TokenCall.Failed){
                $Token = $TokenCall.Response
                break
            }
            Write-Verbose "OAuth $GrantType grant failed: $($TokenCall.ErrorRecord.Exception.Message)"
        }

        if(-not $Token.access_token){
            $Description = if($TokenCall.Json.error_description){ $TokenCall.Json.error_description }else{ $TokenCall.ErrorRecord.Exception.Message }
            Throw "Unable to obtain OAuth access token. Description: $Description"
        }

        $script:SNOWAuth.Token = $Token
        $script:SNOWAuth.Expires = (Get-Date).AddSeconds($Token.expires_in)
    }
}
