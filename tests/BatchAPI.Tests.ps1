$ModulePath = Join-Path ($PSScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {

    BeforeAll {
        #Get mock data
        $BatchRequestResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Invoke-BatchRequest.xml"
        $RestMethodResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Invoke-RestMethod.xml"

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

        #A fresh copy is returned for each call, as the response bodies are decoded in place
        $BatchFixture = Join-Path $PSScriptRoot "MockedResponses/Invoke-BatchRequest.xml"
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*api/now/v1/batch' -and $UseRestMethod.IsPresent } -MockWith {
            Import-Clixml $BatchFixture
        }

        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -notlike '*api/now/v1/batch' -and $UseRestMethod.IsPresent} -MockWith {
            $RestMethodResponse
        }
    }

    Describe "Invoke-SNOWBatch" {
        It "Should make a single rest call for multiple requests (scriptblock)" {
            $Output = Invoke-SNOWBatch -ScriptBlock {
                Set-SNOWUser -Sys_ID 02826bf03710200044e0bfc8bcbe5d3f -Properties @{middle_name="thomas"}
                Set-SNOWUser -Sys_ID 02826bf03710200044e0bfc8bcbe5d3f -Properties @{middle_name="thomas"}
                Set-SNOWUser -Sys_ID 02826bf03710200044e0bfc8bcbe5d3f -Properties @{middle_name="thomas"}
            }
            $Output | Should -Not -BeNullOrEmpty
            $Output.serviced_requests.count | Should -BeExactly 3
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
        }

        It "Should be able to use variables local to the calling function (scriptblock)" {
            function Test-BatchWrapper {
                $LocalUsers = @("bruce.wayne","clark.kent","diana.prince")
                Invoke-SNOWBatch -ScriptBlock {
                    foreach($User in $LocalUsers){
                        New-SNOWUser -user_name $User
                    }
                }
            }
            $Output = Test-BatchWrapper
            $Output | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like '*api/now/v1/batch' -and @(($Body | ConvertFrom-Json).rest_requests).Count -eq 3
            }
        }

        It "Should batch New, Set and Remove commands, while running other commands as normal" {
            $Output = Invoke-SNOWBatch -ScriptBlock {
                $User = Get-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f"
                New-SNOWUser -user_name "bruce.wayne"
                Set-SNOWUser -Sys_ID $User.sys_id -middle_name "thomas"
                Remove-SNOWObject -Table "sys_user" -Sys_ID $User.sys_id -Confirm:$false
            }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*api/now/v2/table/sys_user/*' -and $Method -eq 'GET' }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like '*api/now/v1/batch' -and (@(($Body | ConvertFrom-Json).rest_requests.method) -join ',') -eq 'POST,PATCH,DELETE'
            }
            $script:SNOWBatchMode | Should -BeFalse
        }

        It "Should send a null body for requests without one (PS 5.1 serialised it as {}, which ServiceNow rejects)" {
            $Request = ConvertTo-BatchRequest -URI "api/now/v2/table/sys_user/02826bf03710200044e0bfc8bcbe5d3f" -Method DELETE
            ($Request | ConvertTo-Json -Depth 10 -Compress) | Should -BeLike '*"body":null*'
        }

        It "Should report a response cut short by the batch output limit as a failed request" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*api/now/v1/batch' } -MockWith {
                [PSCustomObject]@{
                    batch_request_id    = '1'
                    serviced_requests   = @([PSCustomObject]@{ id = 'r1'; status_code = 500; status_text = 'Internal Server Error'; body = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"result":[{"a":"b"},{"c":""],"error":{"message":"Transaction cancelled: Max output size reached for current BatchRest transaction","detail":"x"},"status":"failure"}')) })
                    unserviced_requests = @()
                }
            }
            $Request = ConvertTo-BatchRequest -URI "api/now/v2/table/sys_user/02826bf03710200044e0bfc8bcbe5d3f" -Method DELETE
            $Request.id = 'r1'
            $Output = Invoke-SNOWBatch -Requests @($Request) -ErrorVariable BatchError -ErrorAction SilentlyContinue
            $Output.serviced_requests[0].body | Should -BeOfType [string]
            @($BatchError).Count | Should -Be 1
            "$BatchError" | Should -BeLike "*failed with status 500: Transaction cancelled: Max output size reached*"
        }

        It "Should reset batch mode if the scriptblock throws" {
            { Invoke-SNOWBatch -ScriptBlock { throw "boom" } } | Should -Throw "boom"
            $script:SNOWBatchMode | Should -BeFalse
        }

        It "Should warn and not provide output when there are no requests" {
            $Output = Invoke-SNOWBatch -ScriptBlock {
                Get-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f"
            } -WarningVariable Warnings -WarningAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            $Warnings | Should -BeLike "*no batch requests*"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0 -ParameterFilter { $URI -like '*api/now/v1/batch' }
        }

        It "Should accept requests created with -AsBatchRequest" {
            $Requests = @(
                New-SNOWUser -user_name "bruce.wayne" -AsBatchRequest
                Remove-SNOWObject -Table "sys_user" -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -AsBatchRequest
            )
            $Requests[1].url | Should -Be "/api/now/v2/table/sys_user/02826bf03710200044e0bfc8bcbe5d3f"
            $Requests[1].method | Should -Be "DELETE"
            $Output = Invoke-SNOWBatch -Requests $Requests
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*api/now/v1/batch' }
        }

        It "Should split requests into multiple batches" {
            $Requests = 1..5 | ForEach-Object { New-SNOWUser -user_name "user$_" -AsBatchRequest }
            $Output = Invoke-SNOWBatch -Requests $Requests -BatchSize 2
            Should -Invoke Invoke-SNOWWebRequest -Exactly 3 -ParameterFilter { $URI -like '*api/now/v1/batch' }
        }

        It "Should write an error for failed requests within a batch" {
            $Request = New-SNOWUser -user_name "bruce.wayne" -AsBatchRequest
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*api/now/v1/batch' } -MockWith {
                $ErrorBody = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"error":{"message":"Operation Failed","detail":"ACL Exception"}}'))
                [PSCustomObject]@{
                    serviced_requests   = @([PSCustomObject]@{ id = $Request.id; status_code = 403; status_text = "Forbidden"; body = $ErrorBody })
                    unserviced_requests = @()
                }
            }
            $Output = Invoke-SNOWBatch -Requests @($Request) -ErrorVariable BatchErrors -ErrorAction SilentlyContinue
            $BatchErrors | Should -HaveCount 1
            "$($BatchErrors[0])" | Should -BeLike "*status 403*Operation Failed*"
            $Output.serviced_requests[0].body.error.message | Should -Be "Operation Failed"
        }

        It "Should resubmit unserviced requests" {
            $Requests = 1..3 | ForEach-Object { New-SNOWUser -user_name "user$_" -AsBatchRequest }
            $script:BatchCalls = 0
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*api/now/v1/batch' } -MockWith {
                $script:BatchCalls++
                $Submitted = ($Body | ConvertFrom-Json).rest_requests
                if($script:BatchCalls -eq 1){
                    #First call: only the first request is serviced
                    [PSCustomObject]@{
                        serviced_requests   = @([PSCustomObject]@{ id = $Submitted[0].id; status_code = 201; status_text = "Created" })
                        unserviced_requests = @($Submitted[1].id, $Submitted[2].id)
                    }
                }else{
                    [PSCustomObject]@{
                        serviced_requests   = @($Submitted | ForEach-Object { [PSCustomObject]@{ id = $_.id; status_code = 201; status_text = "Created" } })
                        unserviced_requests = @()
                    }
                }
            }
            $Output = Invoke-SNOWBatch -Requests $Requests -WarningAction SilentlyContinue
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter { $URI -like '*api/now/v1/batch' }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*api/now/v1/batch' -and @(($Body | ConvertFrom-Json).rest_requests).Count -eq 2 }
            @($Output.serviced_requests).Count | Should -Be 3
        }

        It "Should write an error if requests are still unserviced after retrying" {
            $Requests = @(New-SNOWUser -user_name "user1" -AsBatchRequest)
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*api/now/v1/batch' } -MockWith {
                [PSCustomObject]@{ serviced_requests = @(); unserviced_requests = @($Requests[0].id) }
            }
            $Output = Invoke-SNOWBatch -Requests $Requests -MaxRetries 1 -WarningAction SilentlyContinue -ErrorVariable BatchErrors -ErrorAction SilentlyContinue
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter { $URI -like '*api/now/v1/batch' }
            "$BatchErrors" | Should -BeLike "*not serviced after 1 retries*"
        }
    }
}
