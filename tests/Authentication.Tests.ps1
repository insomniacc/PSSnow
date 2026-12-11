$ScriptRoot = $PSScriptRoot
$ModulePath = Join-Path ($ScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {
    Describe "Authentication" {
        BeforeAll {
            $RestMethodResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Set-SNOWAuth_oauth.xml"

            $Username = 'DummyUsername'
            $Password = 'DummyPassword'
            $Instance = 'DummyInstance'
            $ClientID = "DummyClientID"
            $ClientSecret = "DummyClientSecret" | ConvertTo-SecureString -AsPlainText -Force
            $SSPassword = $Password | ConvertTo-SecureString -AsPlainText -Force
            $Credential = New-Object PSCredential ($Username, $SSPassword)
            $Command = Get-Command Set-SNOWAuth

            Mock -CommandName Invoke-RestMethod -ParameterFilter { $URI -like "*oauth_token*" -and $Method -eq "POST" } -MockWith { $RestMethodResponse }
            Mock -CommandName Invoke-WebRequest -ParameterFilter { $Uri -like "*/stats.do" }
        }

        Context "Set-SNOWAuth" -tag "Unit" {
            It "Should have parameter '<Parameter>' for <RequiredFor>" -ForEach @(
                @{ Parameter = "Instance"; RequiredFor = 'all rest calls'}
                @{ Parameter = "Credential"; RequiredFor = 'basic authentication'}
                @{ Parameter = "ClientID"; RequiredFor = 'oauth authentication'}
                @{ Parameter = "ClientSecret"; RequiredFor = 'oauth authentication'}
            ) {
                $Command.Parameters.Keys | Should -Contain $parameter -Because "$parameter is required for $RequiredFor"
            }

            It "Should set authentication in script scope [basic]" {
                Set-SNOWAuth -instance $Instance -credential $Credential

                $script:SNOWAuth | Should -BeOfType Hashtable
                $script:SNOWAuth.Instance | Should -BeExactly $Instance
                $script:SNOWAuth.Credential | Should -BeExactly $Credential
                $script:SNOWAuth.type | Should -BeExactly 'basic'
                Should -Invoke Invoke-RestMethod -Exactly 0
            }

            It "Should set authentication in script scope [oauth]" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret

                $script:SNOWAuth | Should -BeOfType Hashtable
                $script:SNOWAuth.Instance | Should -BeExactly $Instance
                $script:SNOWAuth.ClientID | Should -BeExactly $ClientID
                $script:SNOWAuth.ClientSecret | Should -BeOfType SecureString
                $script:SNOWAuth.Token | Should -Not -BeNullOrEmpty
                $script:SNOWAuth.Expires | Should -BeOfType DateTime
                $script:SNOWAuth.type | Should -BeExactly 'oauth'
                Should -Invoke Invoke-RestMethod -Exactly 1
            }

            It "Should renew the token on expiry [oauth]" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret
                Assert-SNOWAuth
                $OriginalExpiry = $script:SNOWAuth.Expires
                $ForcedExpiry = (get-date).AddMinutes(-5)
                $script:SNOWAuth.Expires = $ForcedExpiry
                Assert-SNOWAuth

                $script:SNOWAuth.Expires | Should -BeOfType DateTime
                $script:SNOWAuth.Expires | Should -BeGreaterThan $OriginalExpiry
                $script:SNOWAuth.Expires | Should -BeGreaterThan $ForcedExpiry
                Should -Invoke Invoke-RestMethod -Exactly 2
            }

            It "Should throw an exception if a developer instance is hibernating" {
                Mock -CommandName Invoke-WebRequest -ParameterFilter { $Uri -eq "https://dev12345.service-now.com/stats.do"} -MockWith {@{content="Instance Hibernating page"}}
                { Set-SNOWAuth -Instance "dev12345" -Credential $Credential } | Should -Throw -ExpectedMessage "This servicenow instance is hibernating. Please wake the instance up and use * again."
            }

            It "Should not fail if stats.do cannot be reached on a developer instance" {
                Mock -CommandName Invoke-WebRequest -ParameterFilter { $Uri -eq "https://dev12345.service-now.com/stats.do"} -MockWith { throw "403 Forbidden" }
                { Set-SNOWAuth -Instance "dev12345" -Credential $Credential } | Should -Not -Throw
                $script:SNOWAuth.Instance | Should -Be "dev12345"
            }

            It "Should only check for hibernation on developer instances" {
                Mock -CommandName Invoke-WebRequest -MockWith { throw "stats.do should not be called" }
                { Set-SNOWAuth -Instance "acme" -Credential $Credential } | Should -Not -Throw
                Should -Invoke Invoke-WebRequest -Exactly 0 -ParameterFilter { $Uri -like "*acme*" }
            }

            It "Should resolve '<Value>' to <BaseURL>" -ForEach @(
                @{ Value = "acme"; BaseURL = "https://acme.service-now.com"; ExpectedInstance = "acme" }
                @{ Value = "acme.service-now.com"; BaseURL = "https://acme.service-now.com"; ExpectedInstance = "acme" }
                @{ Value = "https://acme.service-now.com/"; BaseURL = "https://acme.service-now.com"; ExpectedInstance = "acme" }
                @{ Value = "https://acme.service-now.com/nav_to.do?uri=home.do"; BaseURL = "https://acme.service-now.com"; ExpectedInstance = "acme" }
                @{ Value = "itsm.company.com"; BaseURL = "https://itsm.company.com"; ExpectedInstance = "itsm.company.com" }
                @{ Value = "acme.servicenowservices.com"; BaseURL = "https://acme.servicenowservices.com"; ExpectedInstance = "acme.servicenowservices.com" }
                @{ Value = "localhost:8443"; BaseURL = "https://localhost:8443"; ExpectedInstance = "localhost:8443" }
                @{ Value = "https://itsm.company.com:8443/"; BaseURL = "https://itsm.company.com:8443"; ExpectedInstance = "itsm.company.com:8443" }
            ) {
                Set-SNOWAuth -Instance $Value -Credential $Credential
                $script:SNOWAuth.BaseURL | Should -BeExactly $BaseURL
                $script:SNOWAuth.Instance | Should -BeExactly $ExpectedInstance
            }

            It "Should set the retry count [default 3]" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential
                $script:SNOWAuth.MaxRetries | Should -Be 3
                Set-SNOWAuth -Instance $Instance -Credential $Credential -MaxRetries 0
                $script:SNOWAuth.MaxRetries | Should -Be 0
            }
        }

        Context "Proxy" {
            BeforeAll {
                $ProxyURI = [uri]"http://proxy.example.com:8080"
            }

            It "Should use an explicit proxy URI with default credentials" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ProxyURI $ProxyURI
                $script:SNOWAuth.ProxyAuth.proxy | Should -Be $ProxyURI
                $script:SNOWAuth.ProxyAuth.ProxyUseDefaultCredentials | Should -BeTrue
            }

            It "Should use proxy credentials when provided" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ProxyURI $ProxyURI -ProxyCredential $Credential
                $script:SNOWAuth.ProxyAuth.ProxyCredential | Should -Be $Credential
                $script:SNOWAuth.ProxyAuth.ContainsKey('ProxyUseDefaultCredentials') | Should -BeFalse
            }

            It "Should not use a proxy with -BypassDefaultProxy" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -BypassDefaultProxy -WarningAction SilentlyContinue
                if($PSVersionTable.PSEdition -eq "Core"){
                    $script:SNOWAuth.ProxyAuth.NoProxy | Should -BeTrue
                }else{
                    $script:SNOWAuth.ProxyAuth.Count | Should -Be 0
                }
            }

            It "Should pass proxy settings to the OAuth token request" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret -ProxyURI $ProxyURI
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Proxy -eq $ProxyURI -and $ProxyUseDefaultCredentials }
            }

            #? Real WebProxy objects, as the Windows proxy settings are returned by GetSystemWebProxy (bypass list entries are regular expressions)
            It "Should use the system proxy: <Case>" -ForEach @(
                @{ Case = "proxy configured";                   Expected = "http://proxy.example.com:8080/"; SystemProxy = { [System.Net.WebProxy]::new("http://proxy.example.com:8080") } }
                @{ Case = "instance in the bypass list";        Expected = $null; SystemProxy = { [System.Net.WebProxy]::new("http://proxy.example.com:8080", $false, [string[]]@('dummyinstance\.service-now\.com')) } }
                @{ Case = "domain wildcard in the bypass list"; Expected = $null; SystemProxy = { [System.Net.WebProxy]::new("http://proxy.example.com:8080", $false, [string[]]@('.*\.service-now\.com')) } }
                @{ Case = "another host in the bypass list";    Expected = "http://proxy.example.com:8080/"; SystemProxy = { [System.Net.WebProxy]::new("http://proxy.example.com:8080", $false, [string[]]@('intranet\.example\.com')) } }
                @{ Case = "no proxy configured";                Expected = $null; SystemProxy = { [System.Net.WebProxy]::new() } }
                #? A PAC/WPAD result of DIRECT: not reported as bypassed, GetProxy returns the destination itself
                @{ Case = "PAC returning DIRECT";               Expected = $null; SystemProxy = {
                    $Pac = [PSCustomObject]@{}
                    $Pac | Add-Member -MemberType ScriptMethod -Name IsBypassed -Value { param($Uri) $false }
                    $Pac | Add-Member -MemberType ScriptMethod -Name GetProxy -Value { param($Uri) $Uri }
                    $Pac
                } }
                #? PowerShell 7 (HttpWindowsProxy) with no proxy: not bypassed, GetProxy returns null
                @{ Case = "no proxy on PowerShell 7";          Expected = $null; SystemProxy = {
                    $Proxy = [PSCustomObject]@{}
                    $Proxy | Add-Member -MemberType ScriptMethod -Name IsBypassed -Value { param($Uri) $false }
                    $Proxy | Add-Member -MemberType ScriptMethod -Name GetProxy -Value { param($Uri) $null }
                    $Proxy
                } }
                @{ Case = "PAC returning a proxy";              Expected = "http://pac-proxy.example.com:3128/"; SystemProxy = {
                    $Pac = [PSCustomObject]@{}
                    $Pac | Add-Member -MemberType ScriptMethod -Name IsBypassed -Value { param($Uri) $false }
                    $Pac | Add-Member -MemberType ScriptMethod -Name GetProxy -Value { param($Uri) [uri]"http://pac-proxy.example.com:3128" }
                    $Pac
                } }
            ) {
                Mock -CommandName Get-SNOWSystemProxy -MockWith $SystemProxy
                Set-SNOWAuth -Instance $Instance -Credential $Credential
                if($Expected){
                    "$($script:SNOWAuth.ProxyAuth.proxy)" | Should -Be $Expected
                    $script:SNOWAuth.ProxyAuth.ProxyUseDefaultCredentials | Should -BeTrue
                }else{
                    $script:SNOWAuth.ProxyAuth.Count | Should -Be 0
                }
            }

            It "Should not look up the system proxy when -ProxyURI or -BypassDefaultProxy is used" {
                Mock -CommandName Get-SNOWSystemProxy -MockWith { [System.Net.WebProxy]::new("http://system.example.com:8080") }
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ProxyURI $ProxyURI
                Set-SNOWAuth -Instance $Instance -Credential $Credential -BypassDefaultProxy -WarningAction SilentlyContinue
                Should -Invoke Get-SNOWSystemProxy -Exactly 0
            }
        }

        Context "OAuth" {
            It "Should use the client credentials grant when no credential is provided" {
                Set-SNOWAuth -Instance $Instance -ClientId $ClientID -ClientSecret $ClientSecret
                $script:SNOWAuth.type | Should -BeExactly 'oauth'
                $script:SNOWAuth.Token | Should -Not -BeNullOrEmpty
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Body.grant_type -eq 'client_credentials' -and -not $Body.ContainsKey('username') }
            }

            It "Should use the password grant when a credential is provided" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Body.grant_type -eq 'password' -and $Body.username -eq $Username -and $Body.password -eq $Password }
            }

            It "Should apply the web call timeout and basic parsing to the token request" {
                Set-SNOWAuth -Instance $Instance -ClientId $ClientID -ClientSecret $ClientSecret -WebCallTimeoutSeconds 30
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $UseBasicParsing -and ($TimeoutSec -eq 30 -or ($OperationTimeoutSeconds -eq 30 -and $ConnectionTimeoutSeconds -eq 30)) }
            }

            It "Should request the token from a custom domain" {
                Set-SNOWAuth -Instance "itsm.company.com" -ClientId $ClientID -ClientSecret $ClientSecret
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Uri -eq "https://itsm.company.com/oauth_token.do" }
            }

            It "Should use the refresh token on expiry" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret
                $script:SNOWAuth.Token = [PSCustomObject]@{ access_token = "old"; refresh_token = "refresh123"; expires_in = 1800 }
                $script:SNOWAuth.Expires = (Get-Date).AddMinutes(-5)
                Assert-SNOWAuth
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Body.grant_type -eq 'refresh_token' -and $Body.refresh_token -eq 'refresh123' }
            }

            It "Should fall back to the password grant if the refresh token is rejected" {
                Mock -CommandName Invoke-RestMethod -ParameterFilter { $Body.grant_type -eq 'refresh_token' } -MockWith { throw "401 Unauthorized" }
                Set-SNOWAuth -Instance $Instance -Credential $Credential -ClientId $ClientID -ClientSecret $ClientSecret
                $script:SNOWAuth.Token = [PSCustomObject]@{ access_token = "old"; refresh_token = "expired"; expires_in = 1800 }
                $script:SNOWAuth.Expires = (Get-Date).AddMinutes(-5)
                Assert-SNOWAuth
                $script:SNOWAuth.Token.access_token | Should -Not -Be "old"
                $script:SNOWAuth.Expires | Should -BeGreaterThan (Get-Date)
                Should -Invoke Invoke-RestMethod -Exactly 2 -ParameterFilter { $Body.grant_type -eq 'password' }
            }

            It "Should throw a readable error and keep the previous auth when the token request fails" {
                Set-SNOWAuth -Instance $Instance -Credential $Credential
                Mock -CommandName Invoke-RestMethod -ParameterFilter { $URI -like "*oauth_token*" } -MockWith { throw "401 Unauthorized" }
                { Set-SNOWAuth -Instance $Instance -ClientId $ClientID -ClientSecret $ClientSecret } | Should -Throw "Unable to obtain OAuth access token*"
                $script:SNOWAuth.type | Should -BeExactly 'basic'
            }

            It "Should upgrade an auth object from an older version" {
                $script:SNOWAuth = @{ Instance = "legacy"; Type = "basic"; Credential = $Credential }
                Assert-SNOWAuth
                $script:SNOWAuth.BaseURL | Should -BeExactly "https://legacy.service-now.com"
            }
        }
    }
}