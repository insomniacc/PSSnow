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
        $AttachmentID = "a3af695b0a0006871b657c200acf62e0"
    }

    Describe "Rename-SNOWAttachment" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { "" }
        }

        It "Should rename an attachment" {
            $Output = Rename-SNOWAttachment -Sys_ID $AttachmentID -NewName "new name.pdf"
            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/now/v1/attachment/$AttachmentID" -and $Method -eq "PATCH" -and
                $ContentType -eq "application/json;charset=utf-8" -and ($Body | ConvertFrom-Json).file_name -eq "new name.pdf"
            }
        }

        It "Should rename a piped attachment record" {
            [PSCustomObject]@{ sys_id = $AttachmentID; file_name = "image.png" } | Rename-SNOWAttachment -NewName "screenshot.png"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/attachment/$AttachmentID" -and ($Body | ConvertFrom-Json).file_name -eq "screenshot.png" }
        }

        It "Should not rename with -WhatIf" {
            Rename-SNOWAttachment -Sys_ID $AttachmentID -NewName "x.txt" -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }

    Describe "Get-SNOWAttachmentAttribute" {
        It "Should get all attributes and add the attachment sys_id" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith {
                [PSCustomObject]@{ result = @(
                    [PSCustomObject]@{ key = "alt_text"; value = "Diagram" }
                    [PSCustomObject]@{ key = "source"; value = "scanner" }
                ) }
            }
            $Output = Get-SNOWAttachmentAttribute -Sys_ID $AttachmentID
            $Output.Count | Should -Be 2
            $Output[0].attachment_sys_id | Should -Be $AttachmentID
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/attachment/$AttachmentID/attributes" -and $Method -eq "GET" }
        }

        It "Should get a single encoded attribute for a piped attachment" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ key = "alt text"; value = "Diagram" } } }
            $Output = [PSCustomObject]@{ sys_id = $AttachmentID } | Get-SNOWAttachmentAttribute -Key "alt text"
            $Output.value | Should -Be "Diagram"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/attachment/$AttachmentID/attributes/alt%20text" }
        }
    }

    Describe "New/Set/Remove-SNOWAttachmentAttribute" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ key = "alt_text"; value = "Diagram" } } }
        }

        It "Should add an attribute" {
            $Output = New-SNOWAttachmentAttribute -Sys_ID $AttachmentID -Key "alt_text" -Value "Diagram" -PassThru
            $Output.key | Should -Be "alt_text"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -eq "api/now/v1/attachment/$AttachmentID/attributes" -and $Method -eq "POST" -and $Json.key -eq "alt_text" -and $Json.value -eq "Diagram"
            }
        }

        It "Should not return output without -PassThru" {
            New-SNOWAttachmentAttribute -Sys_ID $AttachmentID -Key "alt_text" -Value "Diagram" | Should -BeNullOrEmpty
        }

        It "Should update an attribute from a piped attribute" {
            [PSCustomObject]@{ attachment_sys_id = $AttachmentID; key = "alt_text"; value = "Old" } | Set-SNOWAttachmentAttribute -Value "New"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/now/v1/attachment/$AttachmentID/attributes/alt_text" -and $Method -eq "PUT" -and ($Body | ConvertFrom-Json).value -eq "New"
            }
        }

        It "Should remove a single attribute" {
            Remove-SNOWAttachmentAttribute -Sys_ID $AttachmentID -Key "alt_text" -Confirm:$false
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/attachment/$AttachmentID/attributes/alt_text" -and $Method -eq "DELETE" }
        }

        It "Should remove all attributes" {
            Remove-SNOWAttachmentAttribute -Sys_ID $AttachmentID -All -Confirm:$false
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/v1/attachment/$AttachmentID/attributes" -and $Method -eq "DELETE" }
        }

        It "Should not remove with -WhatIf" {
            Remove-SNOWAttachmentAttribute -Sys_ID $AttachmentID -All -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }
}
