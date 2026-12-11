$ModulePath = Join-Path ($PSScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {

    BeforeAll {
        #Get mock data
        $RestMethodResponse = Import-Clixml "$PSScriptRoot\MockedResponses\New-SNOWImport.xml"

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

    Describe "New-SNOWImport" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like "*import*" -and $Method -eq "POST" -and $UseRestMethod.IsPresent} -MockWith { $RestMethodResponse }
        }

        It "Should a result indicating successful import" {
            $Movies = @(
                @{
                    u_title    = "The Great Banana Heist"
                    u_director = "Benny Banana"
                    u_actor    = "Lily Lime"
                    u_genre    = "Crime/Comedy"
                },
                @{
                    u_title    = "The Revenge of the Ninja Hamsters"
                    u_director = "Hiroshi Hamada"
                    u_actor    = "Sakura Sushi"
                    u_genre    = "Martial Arts/Comedy"
                }
            )
            $Output = $Movies | New-SNOWImport -table "u_moviesimport"

            $Output.count | Should -BeExactly 2
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2
        }
    }

    Describe "New-SNOWImport -Records" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like "*/import/u_moviesimport/insertMultiple*" -and $Method -eq "POST" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ import_set_id = "a1b2c3"; multi_import_set_id = "d4e5f6" }
            }
            $Records = @(
                @{ "Title" = "The Great Banana Heist"; "Director" = "Benny Banana" }
                @{ "Title" = "The Revenge of the Ninja Hamsters"; "Director" = "Hiroshi Hamada" }
            )
        }

        It "Should insert multiple records in a single call" {
            $Output = New-SNOWImport -Table "u_moviesimport" -Records $Records
            $Output.import_set_id | Should -Be "a1b2c3"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                @($Json.records).Count -eq 2 -and $Json.records[0].Title -eq "The Great Banana Heist"
            }
        }

        It "Should keep record keys as provided (column labels are case sensitive)" {
            $Output = New-SNOWImport -Table "u_moviesimport" -Records $Records
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $Body -clike '*"Title"*' }
        }

        It "Should add multi_import_set_id and run_after" {
            $Output = New-SNOWImport -Table "u_moviesimport" -Records $Records -MultiImportSetID "02826bf03710200044e0bfc8bcbe5d3f" -RunAfter "574ed78647e92110d3e5fa8bd36d437e"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/insertMultiple?*multi_import_set_id=02826bf03710200044e0bfc8bcbe5d3f*" -and
                $URI -like "*run_after=574ed78647e92110d3e5fa8bd36d437e*"
            }
        }

        It "Should return a batch request" {
            $Output = New-SNOWImport -Table "u_moviesimport" -Records $Records -AsBatchRequest
            $Output.url | Should -BeLike "/api/now/v1/import/u_moviesimport/insertMultiple*"
            $Output.method | Should -Be "POST"
        }
    }

    Describe "Get-SNOWImport" {
        It "Should get a staging record transform result" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq "GET" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ import_set = "ISET0010001"; staging_table = "u_moviesimport"; result = @([PSCustomObject]@{ status = "inserted" }) }
            }
            $Output = [PSCustomObject]@{ sys_id = "02826bf03710200044e0bfc8bcbe5d3f" } | Get-SNOWImport -Table "u_moviesimport"
            $Output.result.status | Should -Be "inserted"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*api/now/v1/import/u_moviesimport/02826bf03710200044e0bfc8bcbe5d3f" }
        }
    }
}
