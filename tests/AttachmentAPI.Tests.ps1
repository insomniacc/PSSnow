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
        }



        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/v1/attachment/*' -and
            $Method -eq "DELETE" -and
            $UseRestMethod.IsPresent
        } -MockWith {}

        #Get mock data
        $NewAttachment = Import-Clixml "$PSScriptRoot\MockedResponses\New-SNOWAttachment.xml"

        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/attachment/file*' -and
            $URI -notlike "*/file" -and 
            $Method -eq "POST" -and
            $UseRestMethod.IsPresent
        } -MockWith {$NewAttachment}

        #Generic get attachment call
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/attachment*' -and
            $URI -notlike "*/file" -and 
            $Method -eq "GET" -and
            $UseRestMethod.IsPresent
        } -MockWith {$AttachmentRestMethod}

        #paged get attachment call
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/attachment*' -and
            $Method -eq "GET" -and
            -not $UseRestMethod.IsPresent
        } -MockWith {$AttachmentWebRequest}

        #Download attachment to file
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/attachment*' -and
            $URI -like "*/file" -and
            $null -ne $OutFile -and
            $Method -eq "GET" -and
            $UseRestMethod.IsPresent
        } -MockWith {}

        #Return attachment Content
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/attachment*' -and
            $URI -like "*/file" -and
            $Method -eq "GET" -and
            $UseRestMethod.IsPresent
        } -MockWith {"Dummy File Content"}

        #Return binary attachment content (raw bytes)
        $BinaryContent = [byte[]](0x89,0x50,0x4E,0x47,0x0D,0x0A,0x1A,0x0A,0x00,0xFF,0xFE,0x80)
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {
            $URI -like "*/file" -and
            $Method -eq "GET" -and
            -not $UseRestMethod.IsPresent
        } -MockWith { [PSCustomObject]@{ RawContentStream = [System.IO.MemoryStream]::new($BinaryContent) } }
    }

    Describe "Get-SNOWAttachment" {
        BeforeAll {

        }

        BeforeEach {
            #Get mock data
            $AttachmentWebRequest = Import-Clixml "$PSScriptRoot\MockedResponses\Get-SNOWAttachment_WebRequest.xml"
            $AttachmentRestMethod = Import-Clixml "$PSScriptRoot\MockedResponses\Get-SNOWAttachment_RestMethod.xml"
        }

        It "Should directly lookup an attachment record" {
            $Output = Get-SNOWAttachment -Sys_ID "d935469347e16110d3e5fa8bd36d43a8"

            $Output.file_name | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/v1/attachment/d935469347e16110d3e5fa8bd36d43a8" -and
                $UseRestMethod.IsPresent
            }
        }

        It "Should return output from a piped object" {
            $PipedObject = [pscustomobject]@{
                sys_id="d935469347e16110d3e5fa8bd36d43a8"
                sys_class_name="sys_user"
            }
            $Output = $PipedObject | Get-SNOWAttachment

            $Output | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment?sysparm_query=table_sys_id%3Dd935469347e16110d3e5fa8bd36d43a8%5Etable_name%3Dsys_user&sysparm_limit=50&sysparm_offset=0" -and
                -not $UseRestMethod.IsPresent
            }
        }

        It "Should return output from a piped object [-limit 5000]" {
            $PipedObject = [pscustomobject]@{
                sys_id="d935469347e16110d3e5fa8bd36d43a8"
                sys_class_name="sys_user"
            }
            $Output = $PipedObject | Get-SNOWAttachment -limit 5000

            $Output.file_name | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment?sysparm_query=table_sys_id%3Dd935469347e16110d3e5fa8bd36d43a8%5Etable_name%3Dsys_user&sysparm_limit=50&sysparm_offset=0" -and
                -not $UseRestMethod.IsPresent
            }
        }

        It "Should return output from a piped object [-DisregardSourceTable]" {
            $PipedObject = [pscustomobject]@{
                sys_id="d935469347e16110d3e5fa8bd36d43a8"
                sys_class_name="sys_user"
            }
            $Output = $PipedObject | Get-SNOWAttachment -DisregardSourceTable

            $Output | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment?sysparm_query=table_sys_id%3Dd935469347e16110d3e5fa8bd36d43a8&sysparm_limit=50&sysparm_offset=0" -and
                -not $UseRestMethod.IsPresent
            }
        }

        It "Should return output from a query" {
            $Output = Get-SNOWAttachment -Query "file_name=photo" -limit 1

            $Output.file_name | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment?sysparm_query=file_name%3Dphoto&sysparm_limit=1&sysparm_offset=0" -and
                -not $UseRestMethod.IsPresent
            }
        }

        It "Should return binary content as an unmodified byte array with -PassThru" {
            #The mocked attachment record is an image/jpeg
            $Output = Get-SNOWAttachment -Sys_ID "d935469347e16110d3e5fa8bd36d43a8" -PassThru

            $Output.file_name | Should -Not -BeNullOrEmpty
            $Output.content -is [byte[]] | Should -BeTrue
            $Output.content.Length | Should -Be $BinaryContent.Length
            Compare-Object $Output.content $BinaryContent -SyncWindow 0 | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/v1/attachment/d935469347e16110d3e5fa8bd36d43a8" -and
                $UseRestMethod.IsPresent
            }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment/d935469347e16110d3e5fa8bd36d43a8/file" -and
                -not $UseRestMethod.IsPresent
            }
        }

        It "Should return text content as text with -PassThru" {
            $TextAttachment = $AttachmentRestMethod.result | Select-Object -First 1 -Property *
            $TextAttachment.content_type = "text/csv"
            $Output = $TextAttachment | Get-SNOWAttachment -PassThru

            $Output.content | Should -BeExactly "Dummy File Content"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/file" -and $UseRestMethod.IsPresent
            }
        }

        It "Should download through the instance URL, not the download_link host (custom domains)" {
            $TextAttachment = $AttachmentRestMethod.result | Select-Object -First 1 -Property *
            $TextAttachment.content_type = "text/csv"
            $TextAttachment | Add-Member -NotePropertyName download_link -NotePropertyValue "https://other.service-now.com/api/now/v1/attachment/$($TextAttachment.sys_id)/file" -Force
            $null = $TextAttachment | Get-SNOWAttachment -PassThru

            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/now/v1/attachment/$($TextAttachment.sys_id)/file"
            }
        }

        It "Should download the attachment to file" {
            $Output = Get-SNOWAttachment -Sys_ID "d935469347e16110d3e5fa8bd36d43a8" -OutputDestination $TestDrive -Verbose
            
            $Output.file_name | Should -Not -BeNullOrEmpty
            $Output.output_filepath | Should -Be (Join-Path $TestDrive "photo")

            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/v1/attachment/d935469347e16110d3e5fa8bd36d43a8" -and
                $UseRestMethod.IsPresent
            }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment/d935469347e16110d3e5fa8bd36d43a8/file" -and
                $OutFile -eq (Join-Path $TestDrive "photo") -and
                $UseRestMethod.IsPresent
            }
        }

        It "Should download the attachment to file with a custom filename" {
            $Output = Get-SNOWAttachment -Sys_ID "d935469347e16110d3e5fa8bd36d43a8" -OutputDestination $TestDrive -OutputFilename "anything.txt" -Verbose
            
            $Output.file_name | Should -Not -BeNullOrEmpty
            $Output.file_name | Should -Not -Be "anything.txt"
            $Output.output_filepath | Should -Be (Join-Path $TestDrive "anything.txt")

            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/v1/attachment/d935469347e16110d3e5fa8bd36d43a8" -and
                $UseRestMethod.IsPresent
            }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment/d935469347e16110d3e5fa8bd36d43a8/file" -and
                $OutFile -eq (Join-Path $TestDrive "anything.txt") -and
                $UseRestMethod.IsPresent
            }
        }
        It "Should not overwrite an existing file when the overwrite is declined" {
            Set-Content -Path (Join-Path $TestDrive "photo") -Value "existing"
            $Output = Get-SNOWAttachment -Sys_ID "d935469347e16110d3e5fa8bd36d43a8" -OutputDestination $TestDrive -WhatIf

            $Output | Where-Object {$_ -is [bool]} | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0 -ParameterFilter { $OutFile }
            Get-Content (Join-Path $TestDrive "photo") | Should -Be "existing"
        }
    }

    Describe "New-SNOWAttachment" {
        BeforeAll {
            $TestFile = "TestDrive:/HotPotato.txt"
            Set-Content $TestFile -value "BakedPotato"
        }

        It "Should throw when file is not found" {
            $AttachmentSplat = @{
                Sys_ID = "a52eb6cf47e52110d3e5fa8bd36d432a"
                Sys_Class_Name = "sys_user"
                File = (Join-Path $TestDrive "NoPotato.txt")
            }
            $ShouldSplat = @{
                Throw           = $true
                ExpectedMessage = "Cannot validate argument on parameter 'File'. Unable to find file."
                ExceptionType   = ([System.Management.Automation.ParameterBindingException])
            }

            {New-SNOWAttachment @AttachmentSplat} | Should @ShouldSplat
        }

        It "Should create an attachment" {
            $AttachmentSplat = @{
                Sys_ID = "a52eb6cf47e52110d3e5fa8bd36d432a"
                Sys_Class_Name = "sys_user"
                File = (Join-Path $TestDrive "HotPotato.txt")
            }
            $Output = New-SNOWAttachment @AttachmentSplat

            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Method -eq "POST" -and
                $URI -like "*v1/attachment/file?file_name=HotPotato.txt&table_name=sys_user&table_sys_id=a52eb6cf47e52110d3e5fa8bd36d432a" -and
                $UseRestMethod.IsPresent
            }
        }

        It "Should read a relative path from the current PowerShell location" {
            $Content = [byte[]](1..50)
            [System.IO.File]::WriteAllBytes((Join-Path $TestDrive "Relative.bin"), $Content)
            Push-Location $TestDrive
            try{
                #.NET resolves relative paths from the process directory, which is not changed by Set-Location
                [System.Environment]::CurrentDirectory | Should -Not -Be (Get-Location).ProviderPath
                New-SNOWAttachment -File "Relative.bin" -Sys_ID "a52eb6cf47e52110d3e5fa8bd36d432a" -Sys_Class_Name "sys_user"
            }finally{
                Pop-Location
            }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Method -eq "POST" -and $Body.Length -eq 50 -and -not (Compare-Object $Body $Content -SyncWindow 0)
            }
        }

        It "Should URL encode the file name" {
            $Output = New-SNOWAttachment -File (Join-Path $TestDrive "HotPotato.txt") -AttachedFilename "Q1 report & notes #1+2.txt" -Sys_ID "a52eb6cf47e52110d3e5fa8bd36d432a" -Sys_Class_Name "sys_user"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment/file?file_name=Q1%20report%20%26%20notes%20%231%2B2.txt&table_name=sys_user&*"
            }
        }

        It "Should return a batch request with the file content" {
            $Output = New-SNOWAttachment -File (Join-Path $TestDrive "HotPotato.txt") -Sys_ID "a52eb6cf47e52110d3e5fa8bd36d432a" -Sys_Class_Name "sys_user" -AsBatchRequest
            $Output.url | Should -Be "/api/now/v1/attachment/file?file_name=HotPotato.txt&table_name=sys_user&table_sys_id=a52eb6cf47e52110d3e5fa8bd36d432a"
            $Output.method | Should -Be "POST"
            ($Output.headers | Where-Object {$_.name -eq 'Content-Type'}).value | Should -Be "text/plain"
            [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Output.body)).Trim() | Should -Be "BakedPotato"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }

        It "Should create an attachment with an alternative filename" {
            $AttachmentSplat = @{
                Sys_ID = "a52eb6cf47e52110d3e5fa8bd36d432a"
                Sys_Class_Name = "sys_user"
                File = (Join-Path $TestDrive "HotPotato.txt")
                AttachedFilename = "ColdPotato.docx"
            }
            $Output = New-SNOWAttachment @AttachmentSplat

            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Method -eq "POST" -and
                $URI -like "*v1/attachment/file?file_name=ColdPotato.docx&table_name=sys_user&table_sys_id=a52eb6cf47e52110d3e5fa8bd36d432a" -and
                $UseRestMethod.IsPresent
            }
        }

        It "Should create an attachment and return output [-PassThru]" {
            $AttachmentSplat = @{
                Sys_ID = "a52eb6cf47e52110d3e5fa8bd36d432a"
                Sys_Class_Name = "sys_user"
                File = (Join-Path $TestDrive "HotPotato.txt")
                PassThru = $true
            }
            $Output = New-SNOWAttachment @AttachmentSplat
            
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType PsCustomObject
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Method -eq "POST" -and
                $URI -like "*v1/attachment/file?file_name=HotPotato.txt&table_name=sys_user&table_sys_id=a52eb6cf47e52110d3e5fa8bd36d432a" -and
                $UseRestMethod.IsPresent
            }
        }

        It "Should return a batch request" {
            $AttachmentSplat = @{
                Sys_ID = "a52eb6cf47e52110d3e5fa8bd36d432a"
                Sys_Class_Name = "sys_user"
                File = (Join-Path $TestDrive "HotPotato.txt")
                AsBatchRequest = $true
            }
            $Output = New-SNOWAttachment @AttachmentSplat

            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType Hashtable
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {$UseRestMethod.IsPresent} -Exactly 0
        }
    }

    Describe "Remove-SNOWAttachment" {
        It "Should delete an attachment" {
            $Output = Remove-SNOWAttachment -Sys_ID "231018bfc0664604b5b2573578e537f6" -Confirm:$false

            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*v1/attachment/231018bfc0664604b5b2573578e537f6" -and
                $Method -eq "DELETE" -and
                $UseRestMethod.IsPresent
            }
        }
    }

    Describe "Set-SNOWUserPhoto" {
        BeforeAll {
            $TestFile = "TestDrive:/UglyMug.csv"
            Set-Content $TestFile -value "UglyMug.csv"
            $TestPicture = "TestDrive:/UglyMug.jpg"
            Set-Content $TestPicture -value "UglyMug.jpg"

            Mock Get-SNOWAttachment -MockWith {[PSCustomObject]@{sys_id=$SNOWGUID}}
        }
        BeforeEach {
            $SNOWGUID = (new-guid) -replace "-"
        }

        It "Should reject the wrong filetype" {
            $PhotoSplat = @{
                Filepath = (Join-Path $TestDrive "UglyMug.csv")
                Sys_ID = $SNOWGUID
            }
            $ShouldSplat = @{
                Throw           = $true
                ExpectedMessage = "Cannot validate argument on parameter 'Filepath'. Incorrect filetype, must be one of the following: .jpg,.png,.bmp,.gif,.jpeg,.ico,.svg"
                ExceptionType   = ([System.Management.Automation.ParameterBindingException])
            }
            {Set-SNOWUserPhoto @PhotoSplat} | Should @ShouldSplat
        }

        It "Should set a new user photo" {
            $PhotoSplat = @{
                Filepath = (Join-Path $TestDrive "UglyMug.jpg")
                Sys_ID = $SNOWGUID
            }
            Set-SNOWUserPhoto @PhotoSplat

            Should -Invoke Get-SNOWAttachment -Exactly 1

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $Method -eq "DELETE" -and
                $UseRestMethod.IsPresent
            } -Exactly 1

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $Method -eq "POST" -and
                $UseRestMethod.IsPresent
            } -Exactly 1
        }

        It "Should not remove the existing photo if the change is not confirmed" {
            Set-SNOWUserPhoto -Filepath (Join-Path $TestDrive "UglyMug.jpg") -Sys_ID $SNOWGUID -WhatIf
            Should -Invoke Get-SNOWAttachment -Exactly 0
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }

        It "Should not upload a new photo when the existing photo cannot be removed" {
            Mock Remove-SNOWAttachment -MockWith { Write-Error "403 ACL Exception Delete Failed" }
            Set-SNOWUserPhoto -Filepath (Join-Path $TestDrive "UglyMug.jpg") -Sys_ID $SNOWGUID -ErrorVariable PhotoError -ErrorAction SilentlyContinue -WarningVariable PhotoWarning -WarningAction SilentlyContinue
            @($PhotoError).Count | Should -Be 1
            "$PhotoError" | Should -BeLike "*403 ACL Exception Delete Failed*"
            "$PhotoWarning" | Should -BeLike "*Unable to replace the existing photo*"
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $Method -eq "POST" } -Exactly 0
        }

        It "Should set a new user photo and return output [-PassThru]" {
            $PhotoSplat = @{
                Filepath = (Join-Path $TestDrive "UglyMug.jpg")
                Sys_ID = $SNOWGUID
                PassThru = $true
            }
            $output = Set-SNOWUserPhoto @PhotoSplat

            $output | Should -Not -BeNullOrEmpty
            $output | Should -BeOfType PSCustomObject

            Should -Invoke Get-SNOWAttachment -Exactly 1

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $Method -eq "DELETE" -and
                $UseRestMethod.IsPresent
            } -Exactly 1

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $Method -eq "POST" -and
                $UseRestMethod.IsPresent
            } -Exactly 1
        }

        It "Should return a batch request" {
            $PhotoSplat = @{
                Filepath = (Join-Path $TestDrive "UglyMug.jpg")
                Sys_ID = $SNOWGUID
                AsBatchRequest = $true
            }
            $output = Set-SNOWUserPhoto @PhotoSplat

            $output | Should -Not -BeNullOrEmpty
            $output | Should -BeOfType Hashtable

            Should -Invoke Get-SNOWAttachment -Exactly 0
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {$UseRestMethod.IsPresent} -Exactly 0
        }

    }
}