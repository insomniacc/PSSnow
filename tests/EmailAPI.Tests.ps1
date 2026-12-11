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

    Describe "Send-SNOWEmail" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ id = "b963219a44b02200964f63773cd6adfc" } } }
        }

        It "Should send a plain text email" {
            $Output = Send-SNOWEmail -To "user1@example.com" -Subject "Hello" -Body "Test message"
            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -eq "api/now/v1/email" -and $Method -eq "POST" -and $ContentType -eq "application/json;charset=utf-8" -and
                @($Json.to) -contains "user1@example.com" -and $Json.subject -eq "Hello" -and $Json.text -eq "Test message" -and
                -not ($Json.PSObject.Properties.Name -contains 'html') -and -not ($Json.PSObject.Properties.Name -contains 'table_name')
            }
        }

        It "Should send an HTML email to multiple recipients associated with a piped record" {
            $Record = [PSCustomObject]@{ sys_id = "136b2140bd0312004d7d1371f1abbdb6"; sys_class_name = "incident" }
            $Output = $Record | Send-SNOWEmail -To "User One <user1@example.com>","user2@example.com" -Cc "team@example.com" -Subject "Update" -Body "<b>Resolved</b>" -BodyAsHtml -Importance high -Headers @{ "X-Custom" = "header" } -PassThru
            $Output.id | Should -Be "b963219a44b02200964f63773cd6adfc"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                @($Json.to).Count -eq 2 -and @($Json.cc) -contains "team@example.com" -and $Json.html -eq "<b>Resolved</b>" -and
                $Json.table_name -eq "incident" -and $Json.table_record_id -eq "136b2140bd0312004d7d1371f1abbdb6" -and
                $Json.importance -eq "high" -and $Json.headers.'X-Custom' -eq "header" -and -not ($Json.PSObject.Properties.Name -contains 'text')
            }
        }

        It "Should send a single cc/bcc address as an array (ServiceNow rejects a string)" {
            Send-SNOWEmail -To "user1@example.com" -Cc "cc@example.com" -Bcc "bcc@example.com" -Subject "Hello"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Body -like '*"cc":`["cc@example.com"`]*' -and $Body -like '*"bcc":`["bcc@example.com"`]*' -and $Body -like '*"to":`["user1@example.com"`]*'
            }
        }

        It "Should require both -Table and -Sys_ID to associate a record" {
            { Send-SNOWEmail -To "user1@example.com" -Subject "Hello" -Table "incident" } | Should -Throw "*together*"
        }

        It "Should not send with -WhatIf" {
            Send-SNOWEmail -To "user1@example.com" -Subject "Hello" -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }

    Describe "Get-SNOWEmail" {
        It "Should get a piped email with selected fields" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ subject = "Hello"; type = "sent" } } }
            $Output = [PSCustomObject]@{ id = "b963219a44b02200964f63773cd6adfc" } | Get-SNOWEmail -Fields subject,type
            $Output.type | Should -Be "sent"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/email/b963219a44b02200964f63773cd6adfc?sysparm_fields=subject%2Ctype" -and $Method -eq "GET" }
        }
    }
}
