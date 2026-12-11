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

    Describe "Change Management API" {
        BeforeAll {
            $ChangeID = "c83c5e5347c12200e0ef563dbb9a7190"
            $ChangeRecord = [PSCustomObject]@{
                sys_id = [PSCustomObject]@{ value = $ChangeID; display_value = $ChangeID }
                number = [PSCustomObject]@{ value = "CHG0030001"; display_value = "CHG0030001" }
                assignment_group = [PSCustomObject]@{ value = "8a4dde73c6112278017a6a4baf547aa7"; display_value = "Network" }
                __meta = [PSCustomObject]@{ ignoredFields = @() }
            }
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = $ChangeRecord } }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -match 'sn_chg_rest/change(/emergency)?(\?|$)' -and $Method -ne 'POST' } -MockWith { [PSCustomObject]@{ result = @($ChangeRecord, $ChangeRecord) } }
        }

        Context "Get-SNOWChange" {
            It "Should return values by default" {
                $Output = Get-SNOWChange -Sys_ID $ChangeID
                $Output.number | Should -Be "CHG0030001"
                $Output.assignment_group | Should -Be "8a4dde73c6112278017a6a4baf547aa7"
                $Output.__meta | Should -Not -BeNullOrEmpty
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID" -and $Method -eq 'GET' }
            }

            It "Should return display values with -DisplayValue true" {
                (Get-SNOWChange -Sys_ID $ChangeID -DisplayValue true).assignment_group | Should -Be "Network"
            }

            It "Should return value/display_value objects with -DisplayValue all" {
                (Get-SNOWChange -Sys_ID $ChangeID -DisplayValue all).assignment_group.display_value | Should -Be "Network"
            }

            It "Should return no more than -Limit records (the API returns one more than sysparm_limit)" {
                @(Get-SNOWChange -Limit 1).Count | Should -Be 1
                @(Get-SNOWChange).Count | Should -Be 2
            }

            It "Should filter by type and query" {
                $Output = Get-SNOWChange -Type Emergency -Query "active=true" -TextSearch "patch" -Limit 10 -Offset 20
                $Output | Should -HaveCount 2
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change/emergency?sysparm_query=active%3Dtrue&textSearch=patch&sysparm_limit=10&sysparm_offset=20"
                }
            }

            It "Should pipe into other change commands" {
                Get-SNOWChange -Type Emergency | Set-SNOWChange -Properties @{ work_notes = "test" }
                Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID" -and $Method -eq 'PATCH' }
            }
        }

        Context "New/Set/Remove-SNOWChange" {
            It "Should create a <Type> change from the default template" -ForEach @(@{Type='Normal'},@{Type='Emergency'}) {
                $Output = New-SNOWChange -Type $Type -Properties @{ short_description = "Test" } -PassThru
                $Output.number | Should -Be "CHG0030001"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change/$($Type.ToLower())" -and $Method -eq 'POST' -and ($Body | ConvertFrom-Json).short_description -eq "Test"
                }
            }

            It "Should create a change from a model (chg_model in the body, a query parameter is rejected by ServiceNow)" {
                New-SNOWChange -Model "Change Registration" -Properties @{ short_description = "Test" }
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change" -and $Method -eq 'POST' -and
                    ($Body | ConvertFrom-Json).chg_model -eq "Change Registration" -and ($Body | ConvertFrom-Json).short_description -eq "Test"
                }
            }

            It "Should create a standard change from a template" {
                New-SNOWChange -StandardTemplate "92b8544047810200e90d87e8dee490b0"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/standard/92b8544047810200e90d87e8dee490b0" -and $Body -eq '{}' }
            }

            It "Should not return output without -PassThru" {
                New-SNOWChange -Properties @{ short_description = "Test" } | Should -BeNullOrEmpty
            }

            It "Should update a change and send display value fields as encrypted_fields" {
                $Properties = @{ assignment_group = "Network" }
                Set-SNOWChange -Sys_ID $ChangeID -Properties $Properties -DisplayValueFields assignment_group
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $Json = $Body | ConvertFrom-Json
                    $Method -eq 'PATCH' -and $Json.assignment_group -eq "Network" -and $Json.encrypted_fields -eq "assignment_group"
                }
                $Properties.Keys | Should -Be @("assignment_group")
            }

            It "Should delete a change" {
                Remove-SNOWChange -Sys_ID $ChangeID -Confirm:$false
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID" -and $Method -eq 'DELETE' }
            }
        }

        Context "Models, templates and states" {
            It "<Command> should list records" -ForEach @(
                @{ Command = "Get-SNOWChangeModel"; Path = "api/sn_chg_rest/change/model" }
                @{ Command = "Get-SNOWStandardChangeTemplate"; Path = "api/sn_chg_rest/change/standard/template" }
            ) {
                & $Command -TextSearch "reboot" -Limit 5 | Out-Null
                & $Command -Sys_ID $ChangeID | Out-Null
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "$Path`?textSearch=reboot&sysparm_limit=5" }
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "$Path/$ChangeID" }
            }

            It "Should get the next states" {
                Get-SNOWChangeState -Sys_ID $ChangeID | Out-Null
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID/nextstates" -and $Method -eq 'GET' }
            }
        }

        Context "Approvals" {
            It "Should approve a change" {
                Set-SNOWChangeApproval -Sys_ID $ChangeID -State Approved
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change/$ChangeID/approvals" -and $Method -eq 'PATCH' -and ($Body | ConvertFrom-Json).state -eq "approved"
                }
            }

            It "Should reject a change with comments" {
                Set-SNOWChangeApproval -Sys_ID $ChangeID -State Rejected -Comments "No backout plan"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $Json = $Body | ConvertFrom-Json
                    $Json.state -eq "rejected" -and $Json.comments -eq "No backout plan"
                }
            }

            It "Should require comments when rejecting" {
                { Set-SNOWChangeApproval -Sys_ID $ChangeID -State Rejected } | Should -Throw "*Comments*"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 0
            }
        }

        Context "CIs, conflicts, risk and impacted services" {
            It "Should get associated CIs by association type" {
                Get-SNOWChangeCI -Sys_ID $ChangeID -AssociationType Impacted -Limit 5 | Out-Null
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID/ci?association_type=impacted&sysparm_limit=5" }
            }

            It "Should associate CIs" {
                Add-SNOWChangeCI -Sys_ID $ChangeID -AssociationType Affected -CI "3a70f789c0a8ce010091b0ea635b982a","02826bf03710200044e0bfc8bcbe5d3f" -RefreshImpactedServices
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $Json = $Body | ConvertFrom-Json
                    $URI -eq "api/sn_chg_rest/change/$ChangeID/ci" -and $Method -eq 'POST' -and
                    $Json.association_type -eq "affected" -and $Json.cmdb_ci_sys_ids -eq "3a70f789c0a8ce010091b0ea635b982a,02826bf03710200044e0bfc8bcbe5d3f" -and $Json.refresh_impacted_services -eq $true
                }
            }

            It "<Command> should call <Method> <Path>" -ForEach @(
                @{ Command = "Start-SNOWChangeConflictCheck"; Method = "POST"; Path = "/conflict" }
                @{ Command = "Get-SNOWChangeConflict"; Method = "GET"; Path = "/conflict" }
                @{ Command = "Stop-SNOWChangeConflictCheck"; Method = "DELETE"; Path = "/conflict" }
                @{ Command = "Update-SNOWChangeImpactedService"; Method = "POST"; Path = "/refresh_impacted_services" }
            ) {
                $Splat = @{ Sys_ID = $ChangeID }
                if((Get-Command $Command).Parameters.ContainsKey('Confirm')){ $Splat.Confirm = $false }
                & $Command @Splat
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID$Path" -and $Method -eq $Method }
            }

            It "Should recalculate the risk of a standard change" {
                Update-SNOWChangeRisk -Sys_ID $ChangeID
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID/risk" -and $Method -eq 'PATCH' }
            }
        }

        Context "Schedules and workers" {
            BeforeAll {
                $WorkerID = "9b3f62e0a4c87010f87712198fe9cad1"
                Mock -CommandName Start-Sleep -MockWith { }
                Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*schedule*' -or $URI -like '*/ci' } -MockWith {
                    [PSCustomObject]@{ result = [PSCustomObject]@{ worker = [PSCustomObject]@{ sysId = $WorkerID; link = "https://dummy/api/sn_chg_rest/change/worker/$WorkerID" } } }
                }
            }
            BeforeEach {
                $script:WorkerCalls = 0
                Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*change/worker/*' } -MockWith {
                    $script:WorkerCalls++
                    $State = if($script:WorkerCalls -lt 3){ "In-Progress" }else{ "Complete" }
                    [PSCustomObject]@{ result = [PSCustomObject]@{ state = [PSCustomObject]@{ value = 3; display_value = $State }; messages = [PSCustomObject]@{ errorMessages = @() }; payload = "slots" } }
                }
            }

            It "Should start a schedule lookup for a change and return the worker" {
                $Output = Get-SNOWChangeSchedule -Sys_ID $ChangeID
                $Output.worker.sysId | Should -Be $WorkerID
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/$ChangeID/schedule" }
            }

            It "Should look up slots for a CI with a UTC planned start" {
                $Start = [datetime]::new(2027, 1, 15, 9, 30, 0, [System.DateTimeKind]::Utc)
                Get-SNOWChangeSchedule -CI "3a70f789c0a8ce010091b0ea635b982a" -DurationSeconds 3600 -PlannedStart $Start | Out-Null
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change/ci/3a70f789c0a8ce010091b0ea635b982a/schedule?duration_in_seconds=3600&planned_start_time=2027-01-15%2009%3A30%3A00"
                }
            }

            It "Should wait for the worker with -Wait" {
                $Output = Get-SNOWChangeSchedule -Sys_ID $ChangeID -Wait
                $Output.state.display_value | Should -Be "Complete"
                $Output.payload | Should -Be "slots"
                $script:WorkerCalls | Should -Be 3
                Should -Invoke Start-Sleep -Exactly 2
            }

            It "Should schedule into the first available slot" {
                Set-SNOWChangeSchedule -Sys_ID $ChangeID -DurationSeconds 7200 -Wait | Out-Null
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                    $URI -eq "api/sn_chg_rest/change/$ChangeID/schedule/first_available" -and $Method -eq 'PATCH' -and ($Body | ConvertFrom-Json).duration_in_seconds -eq 7200
                }
            }

            It "Should accept a piped worker" {
                $Output = [PSCustomObject]@{ sysId = $WorkerID; link = "x" } | Get-SNOWChangeWorker
                $Output.state.display_value | Should -Be "In-Progress"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_chg_rest/change/worker/$WorkerID" }
            }

            It "Should write an error for a failed worker" {
                Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*change/worker/*' } -MockWith {
                    [PSCustomObject]@{ result = [PSCustomObject]@{ state = [PSCustomObject]@{ value = 4; display_value = "Error" }; messages = [PSCustomObject]@{ errorMessages = @("No slots found") } } }
                }
                { Get-SNOWChangeWorker -Sys_ID $WorkerID -Wait -ErrorAction Stop } | Should -Throw "*No slots found*"
            }

            It "Should time out waiting for a worker" {
                Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*change/worker/*' } -MockWith {
                    Start-Sleep -Milliseconds 1100
                    [PSCustomObject]@{ result = [PSCustomObject]@{ state = [PSCustomObject]@{ value = 1; display_value = "In-Progress" } } }
                }
                { Get-SNOWChangeWorker -Sys_ID $WorkerID -Wait -TimeoutSeconds 1 -ErrorAction Stop } | Should -Throw "*Timed out*"
            }
        }
    }
}
