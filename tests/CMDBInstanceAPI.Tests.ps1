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

    Describe "Get-SNOWCMDBInstance" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq "GET" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = @([PSCustomObject]@{ sys_id = "3a70f789c0a8ce010091b0ea635b982a"; name = "lnx01" }) }
            }
        }

        It "Should list CIs with an encoded query" {
            $Output = Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Query "nameSTARTSWITHlnx^ORDERBYname" -Limit 10
            $Output.name | Should -Be "lnx01"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*api/now/cmdb/instance/cmdb_ci_linux_server?*sysparm_query=nameSTARTSWITHlnx%5eORDERBYname*" -and
                $URI -like "*sysparm_limit=10*"
            }
        }

        It "Should get a single piped CI" {
            $Output = [PSCustomObject]@{ sys_id = "3a70f789c0a8ce010091b0ea635b982a"; sys_class_name = "cmdb_ci_linux_server" } | Get-SNOWCMDBInstance
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*api/now/cmdb/instance/cmdb_ci_linux_server/3a70f789c0a8ce010091b0ea635b982a" }
        }
    }

    Describe "New/Set-SNOWCMDBInstance" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -in "POST","PATCH" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ attributes = [PSCustomObject]@{ sys_id = "3a70f789c0a8ce010091b0ea635b982a" } } }
            }
        }

        It "Should create a CI with relations [-PassThru]" {
            $Relation = @{ target = "02826bf03710200044e0bfc8bcbe5d3f"; type = "1a9cb166f1571100a92eb60da2bce5c5" }
            $Output = New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx01"} -OutboundRelations $Relation -PassThru
            $Output.attributes.sys_id | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -like "*/cmdb/instance/cmdb_ci_linux_server" -and $Method -eq "POST" -and
                $Json.source -eq "ServiceNow" -and $Json.attributes.name -eq "lnx01" -and @($Json.outbound_relations).Count -eq 1 -and
                -not ($Json.PSObject.Properties.Name -contains 'inbound_relations')
            }
        }

        It "Should not return output without -PassThru" {
            New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx01"} | Should -BeNullOrEmpty
        }

        It "Should update a CI" {
            $Output = Set-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -Attributes @{ram="16384"}
            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/cmdb/instance/cmdb_ci_linux_server/3a70f789c0a8ce010091b0ea635b982a" -and $Method -eq "PATCH" -and ($Body | ConvertFrom-Json).attributes.ram -eq "16384"
            }
        }
    }

    Describe "New/Remove-SNOWCMDBRelation" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent } -MockWith { }
        }

        It "Should add relations" {
            $Relation = @{ target = "02826bf03710200044e0bfc8bcbe5d3f"; type = "1a9cb166f1571100a92eb60da2bce5c5" }
            New-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -InboundRelations $Relation
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -like "*/3a70f789c0a8ce010091b0ea635b982a/relation" -and $Method -eq "POST" -and @($Json.inbound_relations).Count -eq 1
            }
        }

        It "Should require at least one relation" {
            { New-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" } | Should -Throw
        }

        It "Should remove a relation" {
            Remove-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Relation_Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -Confirm:$false
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/3a70f789c0a8ce010091b0ea635b982a/relation/02826bf03710200044e0bfc8bcbe5d3f" -and $Method -eq "DELETE"
            }
        }
    }

    Describe "Set-SNOWCMDBInstance -Replace" {
        It "Should use PUT for a full update" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { }
            Set-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -Attributes @{ram="16384"} -Replace
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $Method -eq "PUT" }
        }
    }

    Describe "Get-SNOWCMDBMeta" {
        It "Should get the metadata for a piped class" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ name = "cmdb_ci_linux_server"; parent = "cmdb_ci_server" } } }
            $Output = [PSCustomObject]@{ sys_class_name = "cmdb_ci_linux_server" } | Get-SNOWCMDBMeta
            $Output.parent | Should -Be "cmdb_ci_server"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/cmdb/meta/cmdb_ci_linux_server" -and $Method -eq "GET" }
        }
    }

    Describe "Invoke-SNOWIdentifyReconcile" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ items = @([PSCustomObject]@{ className = "cmdb_ci_linux_server"; operation = "INSERT" }) } } }
            $Items = @(
                @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123" } }
                @{ className = "cmdb_ci_app_server_tomcat"; values = @{ name = "tomcat@lnx01" } }
            )
            $Relations = @( @{ parent = 1; child = 0; type = "Runs on::Runs" } )
        }

        It "Should insert or update CIs with relations" {
            $Output = Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Relations $Relations
            $Output.items[0].operation | Should -Be "INSERT"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -eq "api/now/identifyreconcile?sysparm_data_source=ServiceNow" -and $Method -eq "POST" -and
                @($Json.items).Count -eq 2 -and $Json.items[0].values.serial_number -eq "ABC123" -and $Json.relations[0].type -eq "Runs on::Runs" -and
                -not ($Json.PSObject.Properties.Name -contains 'referenceItems')
            }
        }

        It "Should simulate with -Simulate" {
            Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Simulate | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/now/identifyreconcile/query?sysparm_data_source=ServiceNow" }
        }

        It "Should use the enhanced endpoint with options" {
            Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -PartialCommits -GenerateSummary | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/now/identifyreconcile/enhanced?sysparm_data_source=ServiceNow&options=partial_payloads%3Afalse%2Cpartial_commits%3Atrue%2Cdeduplicate_payloads%3Afalse%2Cgenerate_summary%3Atrue"
            }
        }

        It "Should simulate with enhanced options" {
            Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Simulate -DeduplicatePayloads | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "api/now/identifyreconcile/queryEnhanced?sysparm_data_source=ServiceNow&options=*deduplicate_payloads%3Atrue*" }
        }

        It "Should not commit with -WhatIf" {
            Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }
}
