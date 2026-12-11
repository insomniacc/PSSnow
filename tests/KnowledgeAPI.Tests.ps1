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

    Describe "Get-SNOWKnowledgeArticle" {
        BeforeAll {
            $ArticleID = "0b48fd75474321009db4b5b08b9a71c2"
            $SearchResult = [PSCustomObject]@{ result = [PSCustomObject]@{
                meta     = [PSCustomObject]@{ count = 1 }
                articles = @([PSCustomObject]@{ id = "kb_knowledge:$ArticleID"; number = "KB0000011"; title = "VPN setup" })
            } }
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $SearchResult }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/articles/KB*' -or $URI -like "*/articles/$ArticleID*" } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = $ArticleID; number = "KB0000011"; content = "<p>Full content</p>" } }
            }
        }

        It "Should search articles" {
            $Output = Get-SNOWKnowledgeArticle -Search "vpn setup" -Filter "workflow_state=published" -Fields short_description,author -KnowledgeBase "a7e8a78bff0221009b20ffffffffff17" -Language en,fr -Limit 5 -Offset 10
            $Output.number | Should -Be "KB0000011"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_km_api/knowledge/articles?query=vpn%20setup&filter=workflow_state%3Dpublished&fields=short_description%2Cauthor&kb=a7e8a78bff0221009b20ffffffffff17&language=en%2Cfr&limit=5&offset=10"
            }
        }

        It "Should get <Name> articles" -ForEach @(@{ Name = "featured"; Path = "featured" }, @{ Name = "most viewed"; Path = "most_viewed" }) {
            $Splat = if($Name -eq "featured"){ @{ Featured = $true } }else{ @{ MostViewed = $true } }
            Get-SNOWKnowledgeArticle @Splat -Limit 3 | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_km_api/knowledge/articles/$Path`?limit=3" }
        }

        It "Should get a single article by number with its content" {
            $Output = Get-SNOWKnowledgeArticle -Article "KB0000011" -UpdateView
            $Output.content | Should -Be "<p>Full content</p>"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_km_api/knowledge/articles/KB0000011?update_view=true" }
        }

        It "Should get the full article for piped search results" {
            $Output = Get-SNOWKnowledgeArticle -Search "vpn" | Get-SNOWKnowledgeArticle
            $Output.content | Should -Be "<p>Full content</p>"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_km_api/knowledge/articles/KB0000011" }
        }

        It "Should write an error when the article is not found" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/articles/KB9999999' } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ error_msg = "Knowledge article not found" } }
            }
            $Output = Get-SNOWKnowledgeArticle -Article "KB9999999" -ErrorVariable Err -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            "$Err" | Should -Be "Knowledge article not found: KB9999999"
        }

        It "Should strip the kb_knowledge prefix from search result ids" {
            Get-SNOWKnowledgeArticle -Article "kb_knowledge:$ArticleID" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_km_api/knowledge/articles/$ArticleID" }
        }
    }

    Describe "Get-SNOWKnowledgeArticleAttachment" {
        BeforeAll {
            $Content = [byte[]](0x25,0x50,0x44,0x46,0x00,0xFF,0x80)
            Mock -CommandName Invoke-SNOWWebRequest -MockWith {
                if($OutFile){ [System.IO.File]::WriteAllBytes($OutFile, $Content); [PSCustomObject]@{ StatusCode = 200 } }else{ [PSCustomObject]@{ RawContentStream = [System.IO.MemoryStream]::new($Content) } }
            }
            $Article = "0b48fd75474321009db4b5b08b9a71c2"
            $Attachment = "fedf5614294f4010f877796e70786956"
        }

        It "Should return the content as a byte array" {
            $Output = Get-SNOWKnowledgeArticleAttachment -Article $Article -Sys_ID $Attachment
            $Output -is [byte[]] | Should -BeTrue
            Compare-Object $Output $Content -SyncWindow 0 | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_km_api/knowledge/articles/$Article/attachments/$Attachment" -and -not $UseRestMethod.IsPresent }
        }

        It "Should save piped attachments to a relative path" {
            Push-Location $TestDrive
            try{
                $Output = [PSCustomObject]@{ sys_id = $Attachment; file_name = "guide.pdf" } | Get-SNOWKnowledgeArticleAttachment -Article $Article -OutFile { $_.file_name }
            }finally{
                Pop-Location
            }
            $Output.FullName | Should -Be (Join-Path $TestDrive "guide.pdf")
            [System.IO.File]::ReadAllBytes((Join-Path $TestDrive "guide.pdf")).Length | Should -Be $Content.Length
        }
    }
}
