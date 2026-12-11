$ModulePath = Join-Path ($PSScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {

    BeforeAll {
        $Username = 'DummyUsername'
        $Password = 'DummyPassword'
        $Instance = 'DummyInstance'
        $SSPassword = $Password | ConvertTo-SecureString -AsPlainText -Force
        $Credential = New-Object System.Management.Automation.PSCredential ($Username, $SSPassword)
        $Script:SNOWAuth = @{
            Instance = $Instance
            Credential = $Credential
            Type = 'basic'
            HandleRatelimiting    = $false
            WebCallTimeoutSeconds = 0
        }
    }

    Describe "Invoke-SNOWWebRequest" {
        BeforeAll {
            Mock -CommandName Invoke-RestMethod -MockWith { [PSCustomObject]@{ result = "ok" } }
            Mock -CommandName Invoke-WebRequest -MockWith { [PSCustomObject]@{ Content = "{}" } }
        }

        It "Should prefix relative URIs with the instance" {
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user?sysparm_limit=1"
            $Output.result | Should -Be "ok"
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $URI -eq "https://DummyInstance.service-now.com/api/now/v2/table/sys_user?sysparm_limit=1" }
        }

        It "Should send an empty JSON body with a POST that has no body (scripted REST APIs return 415 without a content type)" {
            Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/update_set/preview/1"
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Body -eq '{}' -and $ContentType -eq 'application/json' }
        }

        It "Should not change the body or content type when they are provided" {
            Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/now/v2/table/incident" -Body '{"a":1}' -ContentType 'application/json;charset=utf-8'
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Body -eq '{"a":1}' -and $ContentType -eq 'application/json;charset=utf-8' }
            Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/now/v2/table/incident"
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $Method -eq 'GET' -and $null -eq $Body }
        }

        It "Should accept -ErrorAction from the caller (PS 5.1 rejects a parameter that is both splatted and explicit)" {
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -ErrorAction Stop } | Should -Not -Throw
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -ErrorAction SilentlyContinue } | Should -Not -Throw
        }

        It "Should add the auth header" {
            $Output = Invoke-SNOWWebRequest -URI "api/now/v2/table/sys_user" -Headers @{Accept = "application/json"}
            Should -Invoke Invoke-WebRequest -Exactly 1 -ParameterFilter { $Headers.Authorization -like "Basic *" -and $Headers.Accept -eq "application/json" }
        }

        It "Should only pass -SkipHeaderValidation on PS Core" {
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -SkipHeaderValidation -WarningAction SilentlyContinue
            if($PSVersionTable.PSEdition -eq "Desktop"){
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { -not $PSBoundParameters.ContainsKey('SkipHeaderValidation') }
            }else{
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $SkipHeaderValidation.IsPresent }
            }
        }

        It "Should use the correct timeout parameter for the PS version" {
            $Script:SNOWAuth.WebCallTimeoutSeconds = 30
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user"
            $Script:SNOWAuth.WebCallTimeoutSeconds = 0
            if($PSVersionTable.PSVersion -ge [version]"7.4"){
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $OperationTimeoutSeconds -eq 30 -and $ConnectionTimeoutSeconds -eq 30 }
            }else{
                Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $TimeoutSec -eq 30 }
            }
        }
    }

    Describe "Invoke-SNOWWebRequest base URL" {
        BeforeAll {
            Mock -CommandName Invoke-RestMethod -MockWith { [PSCustomObject]@{ result = "ok" } }
        }
        AfterEach {
            $Script:SNOWAuth.BaseURL = $null
        }

        It "Should use a custom domain set with Set-SNOWAuth" {
            $Script:SNOWAuth.BaseURL = "https://itsm.company.com"
            Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" | Out-Null
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $URI -eq "https://itsm.company.com/api/now/v2/table/incident" }
        }

        It "Should not modify absolute URIs (e.g attachment download links)" {
            Invoke-SNOWWebRequest -UseRestMethod -URI "https://other.service-now.com/api/now/attachment/1/file" | Out-Null
            Should -Invoke Invoke-RestMethod -Exactly 1 -ParameterFilter { $URI -eq "https://other.service-now.com/api/now/attachment/1/file" }
        }
    }

    Describe "Invoke-SNOWWebRequest errors and retries" {
        BeforeAll {
            Mock -CommandName Start-Sleep -MockWith { }
            function New-HttpError([int]$StatusCode, [string]$Body, [string]$ExceptionType = "System.Net.WebException"){
                $Exception = New-Object $ExceptionType "HTTP request failed"
                if($StatusCode){
                    $Exception | Add-Member -MemberType NoteProperty -Name Response -Value ([PSCustomObject]@{ StatusCode = $StatusCode }) -Force
                }
                $ErrorRecord = [System.Management.Automation.ErrorRecord]::new($Exception, 'HttpError', 'InvalidOperation', $null)
                if($Body){
                    $ErrorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($Body)
                }
                $ErrorRecord
            }
        }

        BeforeEach {
            $script:CallCount = 0
        }

        It "Should include the ServiceNow error message and detail" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 400 '{"error":{"message":"Invalid table u_missing","detail":null},"status":"failure"}') }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/u_missing" -ErrorAction Stop } | Should -Throw "*ServiceNow: Invalid table u_missing [[]*"
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 403 '{"error":{"message":"Operation Failed","detail":"ACL Exception Update Failed due to security constraints"}}') }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -ErrorAction Stop } | Should -Throw "*ServiceNow: Operation Failed (ACL Exception Update Failed due to security constraints) [[]*"
        }

        It "Should include the error returned by the CI/CD API (result.error)" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 404 '{"result":{"status":"3","status_label":"Failed","status_message":"","status_detail":"","error":"Unable to locate application"}}') }
            { Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/app_repo/publish?scope=x_app" -ErrorAction Stop } | Should -Throw "*ServiceNow: Unable to locate application [[]*"
        }

        It "Should include a CI/CD error that is only in result.status_message" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 400 '{"result":{"status":"3","status_label":"Failed","status_message":"Missing parameter: sys_id or scope required","status_detail":"","error":""}}') }
            { Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_cicd/sc/apply_changes?app_scope=x_app" -ErrorAction Stop } | Should -Throw "*ServiceNow: Missing parameter: sys_id or scope required [[]*"
        }

        It "Should explain an API that does not exist on the instance" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 400 '{"error":{"message":"Requested URI does not represent any resource","detail":""},"status":"failure"}') }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/sn_km_api/knowledge/articles" -ErrorAction Stop } | Should -Throw "*plugin that provides it is installed*"
        }

        It "Should keep the original exception as the inner exception" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 404 '{"error":{"message":"No Record found"}}') }
            try{ Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident/1" -ErrorAction Stop }catch{ $Caught = $_ }
            $Caught.Exception.InnerException.Response.StatusCode | Should -Be 404
            $Caught.FullyQualifiedErrorId | Should -BeLike "SNOWWebRequestFailed*"
        }

        It "Should write a non-terminating error and return nothing" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 404 '{"error":{"message":"No Record found"}}') }
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident/1" -ErrorVariable RequestError -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            #? -ErrorVariable also collects errors handled internally (e.g by the retry logic), so only the module's own error is counted
            $SNOWErrors = @($RequestError | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and $_.FullyQualifiedErrorId -like 'SNOWWebRequestFailed*' })
            $SNOWErrors.Count | Should -Be 1
            "$($SNOWErrors[0])" | Should -BeLike "*ServiceNow: No Record found [[]*"
        }

        It "Should not retry client errors" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 400) }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -ErrorAction Stop } | Should -Throw
            Should -Invoke Invoke-RestMethod -Exactly 1
        }

        It "Should retry <StatusCode> responses and succeed" -ForEach @(@{StatusCode = 502}, @{StatusCode = 503}, @{StatusCode = 504}) {
            Mock -CommandName Invoke-RestMethod -MockWith {
                $script:CallCount++
                if($script:CallCount -le 2){ throw (New-HttpError $StatusCode) }
                [PSCustomObject]@{ result = "ok" }
            }
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -Method Post -WarningAction SilentlyContinue
            $Output.result | Should -Be "ok"
            Should -Invoke Invoke-RestMethod -Exactly 3
            Should -Invoke Start-Sleep -Exactly 1 -ParameterFilter { $Seconds -eq 2 }
            Should -Invoke Start-Sleep -Exactly 1 -ParameterFilter { $Seconds -eq 4 }
        }

        It "Should give up after the retry count set with Set-SNOWAuth" {
            $Script:SNOWAuth.MaxRetries = 2
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 503) }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -WarningAction SilentlyContinue -ErrorAction Stop } | Should -Throw
            $Script:SNOWAuth.MaxRetries = $null
            Should -Invoke Invoke-RestMethod -Exactly 3
        }

        It "Should not retry when -MaxRetries is 0" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 503) }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -MaxRetries 0 -ErrorAction Stop } | Should -Throw
            Should -Invoke Invoke-RestMethod -Exactly 1
        }

        It "Should retry timeouts and connection failures for GET requests" {
            Mock -CommandName Invoke-RestMethod -MockWith {
                $script:CallCount++
                if($script:CallCount -eq 1){ throw (New-HttpError 0 $null "System.TimeoutException") }
                [PSCustomObject]@{ result = "ok" }
            }
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -WarningAction SilentlyContinue
            $Output.result | Should -Be "ok"
            Should -Invoke Invoke-RestMethod -Exactly 2
        }

        It "Should not retry timeouts for POST requests (the record may have been created)" {
            Mock -CommandName Invoke-RestMethod -MockWith { throw (New-HttpError 0 $null "System.TimeoutException") }
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/incident" -Method Post -ErrorAction Stop } | Should -Throw
            Should -Invoke Invoke-RestMethod -Exactly 1
        }
    }

    Describe "Invoke-SNOWWebRequest rate limiting" {
        BeforeAll {
            #Builds an exception resembling a 429 response from either PS edition
            $ResetTime = [DateTimeOffset]::UtcNow.AddSeconds(5).ToUnixTimeSeconds()
            $RateLimitHeaders = [PSCustomObject]@{}
            $RateLimitHeaders | Add-Member -MemberType ScriptMethod -Name GetValues -Value {
                param($Name)
                switch($Name){
                    'X-RateLimit-Rule'  { 'dummy_rule' }
                    'X-RateLimit-Limit' { '100' }
                    'X-RateLimit-Reset' { "$ResetTime" }
                }
            }.GetNewClosure()
            $RateLimitException = [System.Net.WebException]::new("Too Many Requests")
            $RateLimitException | Add-Member -MemberType NoteProperty -Name Response -Value ([PSCustomObject]@{ StatusCode = 429; Headers = $RateLimitHeaders }) -Force
            Mock -CommandName Start-Sleep -MockWith { }
        }

        BeforeEach {
            $script:CallCount = 0
            Mock -CommandName Invoke-RestMethod -MockWith {
                $script:CallCount++
                if($script:CallCount -eq 1){ throw $RateLimitException }
                [PSCustomObject]@{ result = "ok" }
            }
        }

        It "Should wait for the rate limit to reset and retry when -HandleRateLimiting is set" {
            $Script:SNOWAuth.HandleRatelimiting = $true
            $Output = Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -WarningAction SilentlyContinue
            $Script:SNOWAuth.HandleRatelimiting = $false

            $Output.result | Should -Be "ok"
            Should -Invoke Invoke-RestMethod -Exactly 2
            Should -Invoke Start-Sleep -Exactly 1 -ParameterFilter { $Seconds -ge 1 -and $Seconds -le 7 }
        }

        It "Should return an error when rate limiting is not handled" {
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -ErrorAction Stop } | Should -Throw "*Rate limit hit, only 100 requests allowed per hour (Rule: dummy_rule)*"
            Should -Invoke Start-Sleep -Exactly 0
        }

        It "Should show the time until reset in whole seconds" {
            { Invoke-SNOWWebRequest -UseRestMethod -URI "api/now/v2/table/sys_user" -ErrorAction Stop } | Should -Throw -ExpectedMessage "*Duration until reset: 00:00:0[0-9] (at *"
        }
    }

    Describe "Invoke-SNOWTableCREATE / Invoke-SNOWTableUPDATE" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { }
        }

        It "Should not modify the -Properties hashtable passed in by the caller" {
            $Properties = @{ first_name = "Bruce" }
            New-SNOWUser -Properties $Properties -last_name "Wayne"
            Set-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -Properties $Properties -last_name "Wayne"
            $Properties.Keys | Should -Be @("first_name")
        }

        It "Should let named parameters override the same key in -Properties" {
            Set-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -Properties @{ last_name = "Kent" } -last_name "Wayne"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { ($Body | ConvertFrom-Json).last_name -eq "Wayne" }
        }
    }

    Describe "Get-SNOWAuth / Invoke-SNOWRestMethod" {
        It "Get-SNOWAuth should return the current authentication" {
            $Auth = Get-SNOWAuth
            $Auth.Instance | Should -Be "DummyInstance"
            $Auth.Type | Should -Be "basic"
        }

        It "Get-SNOWAuth output can be passed back into Set-SNOWAuth" {
            $Auth = Get-SNOWAuth
            Get-SNOWAuth | Set-SNOWAuth
            (Get-SNOWAuth).Instance | Should -Be $Auth.Instance
        }

        It "Invoke-SNOWRestMethod (deprecated) should pass through to Invoke-SNOWWebRequest" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = "ok" } }
            $Output = Invoke-SNOWRestMethod -Uri "api/now/v2/table/sys_user" -Method POST -Body '{"a":1}' -Headers @{ "Content-Type" = "application/json" }
            $Output.result | Should -Be "ok"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $UseRestMethod.IsPresent -and $URI -eq "api/now/v2/table/sys_user" -and $Method -eq "POST" -and $Body -eq '{"a":1}' -and $Headers.'Content-Type' -eq "application/json"
            }
        }
    }

    Describe "Failed requests in a pipeline" {
        BeforeAll {
            #Same helper as the retry tests, an HTTP error with a ServiceNow error body
            function New-PipelineHttpError([int]$StatusCode, [string]$Body){
                if($PSVersionTable.PSEdition -eq 'Desktop'){
                    #PS 5.1 raises a WebException (HttpResponseMessage/HttpResponseException are PS 7 only)
                    $Exception = [System.Net.WebException]::new("The remote server returned an error: ($StatusCode).")
                    $Exception | Add-Member -MemberType NoteProperty -Name Response -Value ([PSCustomObject]@{ StatusCode = $StatusCode }) -Force
                }else{
                    $Response = [System.Net.Http.HttpResponseMessage]::new([System.Net.HttpStatusCode]$StatusCode)
                    $Exception = [Microsoft.PowerShell.Commands.HttpResponseException]::new("Response status code does not indicate success: $StatusCode", $Response)
                }
                $ErrorRecord = [System.Management.Automation.ErrorRecord]::new($Exception, 'HttpError', 'InvalidOperation', $null)
                $ErrorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($Body)
                $ErrorRecord
            }
            $AttachmentID = "a3af695b0a0006871b657c200acf62e0"
            Mock -CommandName Invoke-RestMethod -MockWith {
                if($Uri -like '*/missing'){ throw (New-PipelineHttpError 404 '{"error":{"message":"Attribute not found"}}') }
                [PSCustomObject]@{ result = [PSCustomObject]@{ key = ($Uri -split '/')[-1]; value = "new" } }
            }
        }

        It "Should not output the previous item's result for a failed item" {
            $Output = @("k1","missing","k3") | ForEach-Object { [PSCustomObject]@{ attachment_sys_id = $AttachmentID; key = $_ } } |
                Set-SNOWAttachmentAttribute -Value "new" -PassThru -ErrorVariable PipelineError -ErrorAction SilentlyContinue
            @($Output).key | Should -Be @("k1","k3")
            $SNOWErrors = @($PipelineError | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and $_.FullyQualifiedErrorId -like 'SNOWWebRequestFailed*' })
            $SNOWErrors.Count | Should -Be 1
            "$($SNOWErrors[0])" | Should -BeLike "*ServiceNow: Attribute not found [[]*"
        }

        It "Should add one error per failed item to -ErrorVariable, attributed to <Command>" -ForEach @(
            @{ Command = "Set-SNOWAttachmentAttribute" }
            @{ Command = "Set-SNOWUser" }
        ) {
            Mock -CommandName Invoke-RestMethod -MockWith {
                if($Uri -like '*missing*' -or $Uri -like '*/00000000000000000000000000000000*'){ throw (New-PipelineHttpError 403 '{"error":{"message":"ACL Exception Update Failed"}}') }
                [PSCustomObject]@{ result = [PSCustomObject]@{ key = "k"; sys_id = "s" } }
            }
            if($Command -eq "Set-SNOWUser"){
                $Output = @("11111111111111111111111111111111","00000000000000000000000000000000","33333333333333333333333333333333") | ForEach-Object { [PSCustomObject]@{ sys_id = $_ } } |
                    Set-SNOWUser -middle_name "x" -PassThru -ErrorVariable PipelineError -ErrorAction SilentlyContinue
            }else{
                $Output = @("k1","missing","k3") | ForEach-Object { [PSCustomObject]@{ attachment_sys_id = $AttachmentID; key = $_ } } |
                    Set-SNOWAttachmentAttribute -Value "new" -PassThru -ErrorVariable PipelineError -ErrorAction SilentlyContinue
            }
            @($Output).Count | Should -Be 2
            @($PipelineError).Count | Should -Be 1
            $PipelineError[0].FullyQualifiedErrorId | Should -Be "SNOWWebRequestFailed,$Command"
            $PipelineError[0].InvocationInfo.MyCommand.Name | Should -Be $Command
            "$($PipelineError[0])" | Should -BeLike "*ServiceNow: ACL Exception Update Failed*"
        }

        It "Should not add a retried failure to -ErrorVariable when the retry succeeds" {
            $script:Calls = 0
            Mock -CommandName Start-Sleep -MockWith { }
            Mock -CommandName Invoke-RestMethod -MockWith {
                $script:Calls++
                if($script:Calls -eq 1){ throw (New-PipelineHttpError 503 'Service Unavailable') }
                [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = "s" } }
            }
            $Output = Get-SNOWUser -Sys_ID "11111111111111111111111111111111" -ErrorVariable RetryError -WarningAction SilentlyContinue
            $Output.sys_id | Should -Be "s"
            @($RetryError).Count | Should -Be 0
        }

        It "Should stop at the first failure with -ErrorAction Stop" {
            $script:Collected = [System.Collections.ArrayList]@()
            { @("k1","missing","k3") | ForEach-Object { [PSCustomObject]@{ attachment_sys_id = $AttachmentID; key = $_ } } |
                Set-SNOWAttachmentAttribute -Value "new" -PassThru -ErrorAction Stop | ForEach-Object { [void]$script:Collected.Add($_.key) } } | Should -Throw "*Attribute not found*"
            $script:Collected | Should -Be @("k1")
        }

        It "Should not output a table record for a failed lookup" {
            Mock -CommandName Invoke-RestMethod -MockWith {
                if($Uri -like '*/00000000000000000000000000000000*'){ throw (New-PipelineHttpError 404 '{"error":{"message":"No Record found"}}') }
                [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = ($Uri -split '/|\?')[-2] } }
            }
            $Output = @("11111111111111111111111111111111","00000000000000000000000000000000","33333333333333333333333333333333") |
                ForEach-Object { Get-SNOWUser -Sys_ID $_ -ErrorVariable LookupError -ErrorAction SilentlyContinue }
            @($Output).Count | Should -Be 2
        }

        It "Should not return a knowledge attachment when the download fails" {
            Mock -CommandName Invoke-WebRequest -MockWith { throw (New-PipelineHttpError 404 '{"error":{"message":"Attachment not found"}}') }
            $Output = Get-SNOWKnowledgeArticleAttachment -Article $AttachmentID -Sys_ID $AttachmentID -ErrorVariable DownloadError -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            @($DownloadError | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and $_.FullyQualifiedErrorId -like 'SNOWWebRequestFailed*' }).Count | Should -Be 1
            #? No second error from calling a method on the missing response
            @($DownloadError | Where-Object { "$_" -like '*null-valued*' }).Count | Should -Be 0
            $OutFile = Join-Path $TestDrive "kb.pdf"
            Get-SNOWKnowledgeArticleAttachment -Article $AttachmentID -Sys_ID $AttachmentID -OutFile $OutFile -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Should not output an attachment record when its download fails" {
            Mock -CommandName Invoke-WebRequest -MockWith { throw (New-PipelineHttpError 404 '{"error":{"message":"Attachment not found"}}') }
            $Attachment = [PSCustomObject]@{ sys_id = $AttachmentID; file_name = "a.pdf"; content_type = "application/pdf"; download_link = "https://dummy/api/now/v1/attachment/$AttachmentID/file" }
            Mock -CommandName Invoke-RestMethod -MockWith { [PSCustomObject]@{ result = $Attachment } }
            $Output = Get-SNOWAttachment -Sys_ID $AttachmentID -PassThru -ErrorVariable DownloadError -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            "$DownloadError" | Should -BeLike "*Attachment not found ``[api/now/v1/attachment/$AttachmentID/file``]"
            @($DownloadError).Count | Should -Be 1
        }
    }

    Describe "Module manifest" {
        BeforeAll {
            $ManifestPath = Join-Path ($PSScriptRoot | Split-Path -Parent) (Join-Path "src" "PSSnow.psd1")
        }

        It "Should pass Test-ModuleManifest on every platform" {
            { Test-ModuleManifest -Path $ManifestPath -ErrorAction Stop } | Should -Not -Throw
        }

        It "Should not require System.Web" {
            (Import-PowerShellDataFile $ManifestPath).RequiredAssemblies | Should -BeNullOrEmpty
        }
    }

    Describe "Table query strings" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = @() } }
        }

        It "Should build '<Expected>' without an empty parameter" -ForEach @(
            @{ Splat = @{ limit = 5 };                                                Expected = "api/now/v2/table/sys_user?sysparm_query=ORDERBYsys_id&sysparm_limit=5&sysparm_offset=0" }
            @{ Splat = @{ Sys_ID = "11111111111111111111111111111111" };              Expected = "api/now/v2/table/sys_user/11111111111111111111111111111111?sysparm_limit=1000" }
            @{ Splat = @{ user_name = "bob"; limit = 5; fields = "name","email" };    Expected = "api/now/v2/table/sys_user?user_name=bob&sysparm_query=ORDERBYsys_id&sysparm_fields=name,email&sysparm_limit=5&sysparm_offset=0" }
        ) {
            Get-SNOWUser @Splat | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq $Expected } -Scope It
        }
    }
}
