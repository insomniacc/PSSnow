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

    Describe "Get-SNOWStatistic" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ stats = [PSCustomObject]@{ count = "42" } } }
            }
        }

        It "Should return a count" {
            $Output = Get-SNOWStatistic -Table "incident" -Count -Query "active=true^priority=1"
            $Output.stats.count | Should -Be "42"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*api/now/v1/stats/incident*sysparm_count=true*" -and
                $URI -like "*sysparm_query=active%3Dtrue%5Epriority%3D1*"
            }
        }

        It "Should apply field aggregation and grouping" {
            $Output = Get-SNOWStatistic -Table "incident" -Fields "reassignment_count" -FieldAggregation "avg" -GroupBy "assignment_group","priority"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*sysparm_avg_fields=reassignment_count*" -and $URI -like "*sysparm_group_by=assignment_group%2Cpriority*"
            }
        }

        It "Should throw when -Fields is used without -FieldAggregation" {
            { Get-SNOWStatistic -Table "incident" -Fields "reassignment_count" } | Should -Throw "*FieldAggregation*"
        }
    }
}
