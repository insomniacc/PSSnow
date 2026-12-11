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
        $ProgressID = "a4fae8911bdc00103d374087bc4bcbbd"
        $ResultsID = "2891389d1b1040103d374087bc4bcb09"
        $RollbackID = "e3b0d3e91b5e1010e2ad6283cc4bcb2a"
        $AppID = "90eb8d3a1b1e1010e2ad6283cc4bcbd5"
        #A pending CI/CD response, as returned by the asynchronous endpoints
        $PendingResponse = [PSCustomObject]@{
            result = [PSCustomObject]@{
                links = [PSCustomObject]@{
                    progress = [PSCustomObject]@{ id = $ProgressID; url = "https://dummy/api/sn_cicd/progress/$ProgressID" }
                    results  = [PSCustomObject]@{ id = $ResultsID; url = "https://dummy/api/sn_cicd/app/batch/results/$ResultsID" }
                    rollback = [PSCustomObject]@{ id = $RollbackID }
                }
                status         = "0"
                status_label   = "Pending"
                percent_complete = 0
            }
        }
    }

    Describe "Get-SNOWCICDProgress" {
        BeforeAll {
            Mock -CommandName Start-Sleep -MockWith {}
        }

        It "Should get progress by id" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "1"; status_label = "Running" } } }
            $Output = Get-SNOWCICDProgress -ID $ProgressID
            $Output.status_label | Should -Be "Running"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/progress/$ProgressID" -and $Method -eq "GET" }
            Should -Invoke Start-Sleep -Exactly 0
        }

        It "Should get progress for a piped CI/CD response and a piped progress link" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "2" } } }
            $PendingResponse.result | Get-SNOWCICDProgress | Out-Null
            $PendingResponse.result.links.progress | Get-SNOWCICDProgress | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter { $URI -eq "api/sn_cicd/progress/$ProgressID" }
        }

        It "Should use the instance scan result endpoint with -InstanceScan" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "2" } } }
            Get-SNOWCICDProgress -ID $ProgressID -InstanceScan | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/instance_scan/result/$ProgressID" }
        }

        It "Should poll with -Wait until the operation succeeds" {
            $script:ProgressCalls = 0
            Mock -CommandName Invoke-SNOWWebRequest -MockWith {
                $script:ProgressCalls++
                $Status = if($script:ProgressCalls -lt 3){ "1" }else{ "2" }
                [PSCustomObject]@{ result = [PSCustomObject]@{ status = $Status; status_label = "x"; percent_complete = 50 } }
            }
            $Output = Get-SNOWCICDProgress -ID $ProgressID -Wait -PollSeconds 1
            $Output.status | Should -Be "2"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 3
            Should -Invoke Start-Sleep -Exactly 2
        }

        It "Should write an error and return the progress when the operation fails" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "3"; error = "Version already exists" } } }
            $Output = Get-SNOWCICDProgress -ID $ProgressID -Wait -ErrorVariable ProgressError -ErrorAction SilentlyContinue
            $Output.status | Should -Be "3"
            "$ProgressError" | Should -BeLike "*failed: Version already exists*"
        }

        It "Should include the status detail in the error when the operation fails" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "3"; error = ""; status_message = "This operation failed"; status_detail = "Repository authentication failed, check credentials" } } }
            Get-SNOWCICDProgress -ID $ProgressID -Wait -ErrorVariable ProgressError -ErrorAction SilentlyContinue | Out-Null
            "$ProgressError" | Should -Be "CI/CD operation $ProgressID failed: This operation failed | Repository authentication failed, check credentials"
        }

        It "Should not repeat the reason when the message and detail match" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "3"; error = ""; status_message = "SNC apps must be registered"; status_detail = "SNC apps must be registered" } } }
            Get-SNOWCICDProgress -ID $ProgressID -Wait -ErrorVariable ProgressError -ErrorAction SilentlyContinue | Out-Null
            "$ProgressError" | Should -Be "CI/CD operation $ProgressID failed: SNC apps must be registered"
        }

        It "Should time out" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ status = "1"; status_label = "Running" } } }
            Mock -CommandName Start-Sleep -MockWith { Microsoft.PowerShell.Utility\Start-Sleep -Milliseconds 1100 }
            Get-SNOWCICDProgress -ID $ProgressID -Wait -TimeoutSeconds 1 -PollSeconds 1 -ErrorVariable ProgressError -ErrorAction SilentlyContinue | Out-Null
            "$ProgressError" | Should -BeLike "*Timed out*"
        }

        It "Should error when a piped object has no progress id" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith {}
            [PSCustomObject]@{ links = [PSCustomObject]@{} } | Get-SNOWCICDProgress -ErrorVariable ProgressError -ErrorAction SilentlyContinue
            "$ProgressError" | Should -BeLike "*does not contain a progress id*"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }

    Describe "Application repository" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
        }

        It "Should install an application by scope" {
            $Output = Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.2"
            $Output.links.progress.id | Should -Be $ProgressID
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/app_repo/install?scope=x_acme_app&version=1.0.2" -and $Method -eq "POST" }
        }

        It "Should install an application by sys_id with base app options" {
            Install-SNOWCICDApp -Sys_ID $AppID -BaseAppVersion "2.0.0" -AutoUpgradeBaseApp $false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/app_repo/install?sys_id=$AppID&base_app_version=2.0.0&auto_upgrade_base_app=false" }
        }

        It "Should publish an application with encoded developer notes" {
            Publish-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3" -DevNotes "Fixes & tweaks" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/app_repo/publish?scope=x_acme_app&version=1.0.3&dev_notes=Fixes%20%26%20tweaks" -and $Method -eq "POST" }
        }

        It "Should roll back an application" {
            Undo-SNOWCICDApp -Sys_ID $AppID -Version "1.0.1" -Confirm:$false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/app_repo/rollback?sys_id=$AppID&version=1.0.1" -and $Method -eq "POST" }
        }

        It "Should not roll back with -WhatIf" {
            Undo-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.1" -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }

        It "Should import an application from source control" {
            Import-SNOWCICDApp -RepoUrl "https://github.com/acme/app.git" -Branch "main" -CredentialSysID "555f0bde83cd1310c0b374f6feaad379" -AutoUpgradeBaseApp $false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/sc/import?repo_url=https%3A%2F%2Fgithub.com%2Facme%2Fapp.git&branch_name=main&credential_sys_id=555f0bde83cd1310c0b374f6feaad379&auto_upgrade_base_app=false" -and $Method -eq "POST"
            }
        }

        It "Should apply source control changes" {
            Sync-SNOWCICDSourceControl -Scope "x_acme_app" -Branch "release/1.1" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/sc/apply_changes?app_scope=x_acme_app&branch_name=release%2F1.1" }
        }

        It "Should apply a stash" {
            Sync-SNOWCICDSourceControl -Stash $RollbackID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/sc/apply_stash/$RollbackID" -and $Method -eq "POST" }
        }
    }

    Describe "Batch install" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
        }

        It "Should install a batch of packages" {
            $Packages = @(
                @{ id = $AppID; type = "application"; requested_version = "1.0.2"; load_demo_data = $true }
                @{ id = "com.glide.continuousdelivery"; type = "plugin" }
            )
            $Output = Install-SNOWCICDBatch -Name "Release 42" -Package $Packages -Notes "Quarterly"
            $Output.links.rollback.id | Should -Be $RollbackID
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -eq "api/sn_cicd/app/batch/install" -and $Method -eq "POST" -and $ContentType -eq "application/json;charset=utf-8" -and
                $Json.name -eq "Release 42" -and $Json.notes -eq "Quarterly" -and @($Json.packages).Count -eq 2 -and
                $Json.packages[0].load_demo_data -eq $true -and $Json.packages[1].type -eq "plugin"
            }
        }

        It "Should send a single package as an array" {
            Install-SNOWCICDBatch -Name "One" -Package @{ id = "com.glide.continuousdelivery"; type = "plugin" } | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $Body -like '*"packages":`[{*' -and $Body -notlike '*notes*' }
        }

        It "Should get batch results from a piped response" {
            $PendingResponse.result | Get-SNOWCICDBatchResult | Out-Null
            Get-SNOWCICDBatchResult -ID $ResultsID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter { $URI -eq "api/sn_cicd/app/batch/results/$ResultsID" -and $Method -eq "GET" }
        }

        It "Should roll back a piped batch install" {
            $PendingResponse.result | Undo-SNOWCICDBatch -Confirm:$false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/app/batch/rollback/$RollbackID" -and $Method -eq "POST" }
        }
    }

    Describe "Plugins" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
        }

        It "Should activate a plugin" {
            "com.servicenow_now_calendar" | Enable-SNOWCICDPlugin | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/plugin/com.servicenow_now_calendar/activate" -and $Method -eq "POST" }
        }

        It "Should roll back a plugin" {
            Undo-SNOWCICDPlugin -ID "com.servicenow_now_calendar" -Confirm:$false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/plugin/com.servicenow_now_calendar/rollback" }
        }
    }

    Describe "Start-SNOWCICDInstanceScan" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
            $SuiteID = "0f5e3c7d1b6e0010e2ad6283cc4bcb71"
        }

        It "Should run a full scan" {
            Start-SNOWCICDInstanceScan -Full | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/instance_scan/full_scan" -and $Method -eq "POST" -and -not $Body }
        }

        It "Should run a point scan for a piped record" {
            [PSCustomObject]@{ sys_id = $AppID; sys_class_name = "incident" } | Start-SNOWCICDInstanceScan | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/instance_scan/point_scan?target_table=incident&target_sys_id=$AppID" }
        }

        It "Should run a suite scan against scoped apps" {
            Start-SNOWCICDInstanceScan -Suite $SuiteID -ScopedApp $AppID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/instance_scan/suite_scan/$SuiteID/scoped_apps" -and $ContentType -eq "application/json;charset=utf-8" -and
                @(($Body | ConvertFrom-Json).app_scope_sys_ids).Count -eq 1
            }
        }

        It "Should run a suite scan against update sets" {
            Start-SNOWCICDInstanceScan -Suite $SuiteID -UpdateSet $AppID,$RollbackID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/instance_scan/suite_scan/$SuiteID/update_sets" -and @(($Body | ConvertFrom-Json).update_set_sys_ids).Count -eq 2
            }
        }

        It "Should re-run a suite scan" {
            Start-SNOWCICDInstanceScan -Combo $SuiteID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/instance_scan/suite_scan/combo/$SuiteID" }
        }

        It "Should not scan with -WhatIf" {
            Start-SNOWCICDInstanceScan -Full -WhatIf
            Should -Invoke Invoke-SNOWWebRequest -Exactly 0
        }
    }

    Describe "Test suites" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
        }

        It "Should run a test suite by name" {
            Start-SNOWCICDTestSuite -Name "Smoke tests" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/testsuite/run?test_suite_name=Smoke%20tests" -and $Method -eq "POST" }
        }

        It "Should run a test suite by sys_id with runner options" {
            Start-SNOWCICDTestSuite -Sys_ID $AppID -Browser Chrome -BrowserVersion 120 -OSName Windows -RunInCloud -PerformanceRun | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/testsuite/run?test_suite_sys_id=$AppID&browser_name=chrome&browser_version=120&os_name=Windows&is_performance_run=true&run_in_cloud=true"
            }
        }

        It "Should get test suite results from a piped progress response" {
            $PendingResponse.result | Get-SNOWCICDTestSuiteResult | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/testsuite/results/$ResultsID" -and $Method -eq "GET" }
        }
    }

    Describe "Update sets" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $PendingResponse }
            $UpdateSetID = "73dd24e39dcd1e10f877036c70ae59ae"
            $RemoteID = "4ee89999c9e19e10f877184664aecd42"
        }

        It "Should create an update set" {
            New-SNOWCICDUpdateSet -Name "CHG0040007 - Approvals" -Scope "global" -Description "Approval changes" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/update_set/create?update_set_name=CHG0040007%20-%20Approvals&scope=global&description=Approval%20changes" -and $Method -eq "POST"
            }
        }

        It "Should retrieve an update set" {
            Receive-SNOWCICDUpdateSet -Sys_ID $UpdateSetID -SourceSysID $RemoteID -AutoPreview -CleanupRetrieved | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/update_set/retrieve?update_set_id=$UpdateSetID&update_source_id=$RemoteID&auto_preview=true&cleanup_retrieved=true"
            }
        }

        It "Should preview an update set" {
            [PSCustomObject]@{ sys_id = $RemoteID } | Test-SNOWCICDUpdateSet | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/preview/$RemoteID" -and $Method -eq "POST" }
        }

        It "Should commit a single update set" {
            Install-SNOWCICDUpdateSet -Sys_ID $RemoteID | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/update_set/commit/$RemoteID" -and ($Body | ConvertFrom-Json).force_commit -eq "false"
            }
        }

        It "Should commit multiple update sets in order with -Force" {
            Install-SNOWCICDUpdateSet -Sys_ID $RemoteID,$UpdateSetID -Force | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_cicd/update_set/commitMultiple?remote_update_set_ids=$RemoteID%2C$UpdateSetID" -and ($Body | ConvertFrom-Json).force_commit -eq "true"
            }
        }

        It "Should back out an update set" {
            Undo-SNOWCICDUpdateSet -Sys_ID $UpdateSetID -Confirm:$false | Out-Null
            Undo-SNOWCICDUpdateSet -Sys_ID $UpdateSetID -KeepInstalls -Confirm:$false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/back_out?update_set_id=$UpdateSetID" }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/back_out?update_set_id=$UpdateSetID&rollback_installs=false" }
        }

        It "Should back out the update set from piped commit progress (local_update_set_id)" {
            [PSCustomObject]@{ status = "2"; remote_update_set_id = $RemoteID; local_update_set_id = $UpdateSetID } | Undo-SNOWCICDUpdateSet -Confirm:$false | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/back_out?update_set_id=$UpdateSetID" }
        }

        It "Should preview and commit from piped retrieve progress (remote_update_set_id)" {
            $Retrieved = [PSCustomObject]@{ status = "2"; remote_update_set_id = $RemoteID }
            $Retrieved | Test-SNOWCICDUpdateSet | Out-Null
            $Retrieved | Install-SNOWCICDUpdateSet | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/preview/$RemoteID" }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_cicd/update_set/commit/$RemoteID" }
        }
    }
}
