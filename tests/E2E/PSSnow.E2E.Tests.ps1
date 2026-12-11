<#
    End-to-end tests against a live ServiceNow instance (a personal developer instance is recommended).
    Skipped unless the instance details are set, and excluded from ./Build.ps1 -Test (run ./Build.ps1 -EndToEnd).

        $env:PSSNOW_E2E_INSTANCE     = 'dev12345'        # instance name, host name or URL
        $env:PSSNOW_E2E_USERNAME     = 'admin'           # basic authentication, or the OAuth password grant with a client ID
        $env:PSSNOW_E2E_PASSWORD     = '...'
        $env:PSSNOW_E2E_CLIENTID     = '...'             # optional, OAuth (client credentials grant without a username)
        $env:PSSNOW_E2E_CLIENTSECRET = '...'

    The account needs admin (or rights to delete everything the tests create), as each section removes its own records.
    Records are named with a random tag (PSSnowE2E<number>) so leftovers from an interrupted run are easy to find.
    Uses demo data that ships with a developer instance (e.g the Standard Laptop catalog item), tests that need missing demo data are skipped.
    Not covered: CI/CD (installs, scans and update set transfers change the instance and take minutes) and the Knowledge API when the plugin is not active.
#>

BeforeDiscovery {
    $SkipE2E = -not $env:PSSNOW_E2E_INSTANCE
}

BeforeAll {
    $ModulePath = Join-Path ($PSScriptRoot | Split-Path -Parent | Split-Path -Parent) "src"
    Import-Module (Join-Path $ModulePath "PSSnow.psd1") -Force -ErrorAction Stop

    $AuthSplat = @{ Instance = $env:PSSNOW_E2E_INSTANCE }
    if($env:PSSNOW_E2E_USERNAME){
        $AuthSplat.Credential = [pscredential]::new($env:PSSNOW_E2E_USERNAME, (ConvertTo-SecureString $env:PSSNOW_E2E_PASSWORD -AsPlainText -Force))
    }
    if($env:PSSNOW_E2E_CLIENTID){
        $AuthSplat.ClientID = $env:PSSNOW_E2E_CLIENTID
        $AuthSplat.ClientSecret = ConvertTo-SecureString $env:PSSNOW_E2E_CLIENTSECRET -AsPlainText -Force
    }
    if($env:PSSNOW_E2E_INSTANCE){
        Set-SNOWAuth @AuthSplat
    }

    $script:Tag = "PSSnowE2E$(Get-Random -Minimum 10000 -Maximum 99999)"
    $PSDefaultParameterValues['*-SNOW*:Confirm'] = $false

    #A 1x1 PNG for user photos
    $script:PhotoPath = Join-Path $TestDrive "photo.png"
    [System.IO.File]::WriteAllBytes($script:PhotoPath, [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='))

    function Get-Value($Field){
        #Fields from the Change Management API are objects with value and display_value
        if($null -ne $Field -and $Field.PSObject.Properties['value']){ $Field.value }else{ $Field }
    }

    function Remove-E2ERecord([string]$Table, [string]$Query){
        Get-SNOWObject -Table $Table -Query $Query -Fields sys_id -ErrorAction SilentlyContinue | ForEach-Object {
            Remove-SNOWObject -Table $Table -Sys_ID $_.sys_id -ErrorAction SilentlyContinue
        }
    }
}

Describe "PSSnow end to end" -Tag 'E2E' -Skip:$SkipE2E {

    AfterAll {
        #Anything a failed test left behind
        foreach($Table in 'incident','problem','change_request','task','sc_task','sc_req_item','sc_request'){
            Remove-E2ERecord -Table $Table -Query "short_descriptionLIKE$script:Tag"
        }
        foreach($Table in 'sys_user_group','cmn_location','cmn_department','cmdb_ci'){
            Remove-E2ERecord -Table $Table -Query "nameLIKE$($script:Tag.ToLower())^ORnameLIKE$script:Tag"
        }
        Remove-E2ERecord -Table sys_user -Query "user_nameLIKE$($script:Tag.ToLower())"
    }

    Context "Authentication and web requests" {
        It "Get-SNOWAuth returns the instance" {
            (Get-SNOWAuth).BaseURL | Should -BeLike "https://*"
        }

        It "Invoke-SNOWWebRequest returns the raw response" {
            $Response = Invoke-SNOWWebRequest -URI "api/now/v2/table/sys_user?sysparm_limit=1&sysparm_fields=sys_id"
            $Response.StatusCode | Should -Be 200
            $Response.Headers.'X-Total-Count' | Should -Not -BeNullOrEmpty
        }

        It "Invoke-SNOWRestMethod returns the parsed response" {
            (Invoke-SNOWRestMethod -Uri "api/now/v2/table/sys_user?sysparm_limit=1&sysparm_fields=sys_id").result.sys_id | Should -Not -BeNullOrEmpty
        }

        It "A failed request writes one error, attributed to the command that was called" {
            $Output = Get-SNOWObject -Table "u_pssnow_no_such_table" -Limit 1 -ErrorVariable E2EError -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            @($E2EError).Count | Should -Be 1
            $E2EError[0].FullyQualifiedErrorId | Should -Be 'SNOWWebRequestFailed,Get-SNOWObject'
            "$($E2EError[0])" | Should -BeLike "*Invalid table*"
        }

        It "-ErrorAction Stop throws" {
            { Get-SNOWUser -Sys_ID '00000000000000000000000000000000' -ErrorAction Stop } | Should -Throw "*No Record found*"
        }
    }

    Context "Table API" {
        It "Creates a user with non-ASCII names and a photo" {
            $script:User = New-SNOWUser -user_name "$($script:Tag.ToLower()).user" -first_name 'Zoë' -last_name 'Müller' -email "$($script:Tag.ToLower())@example.com" -photo $script:PhotoPath -PassThru
            $script:User.sys_id | Should -Not -BeNullOrEmpty
            $script:User.first_name | Should -Be 'Zoë'
            @(Get-SNOWAttachment -Query "table_name=ZZ_YYsys_user^table_sys_id=$($script:User.sys_id)").Count | Should -Be 1
        }

        It "Reads a user by field, sys_id, fields and display value" {
            (Get-SNOWUser -user_name "$($script:Tag.ToLower()).user").last_name | Should -Be 'Müller'
            (Get-SNOWUser -Sys_ID $script:User.sys_id).sys_id | Should -Be $script:User.sys_id
            $Fields = Get-SNOWUser -Sys_ID $script:User.sys_id -Fields user_name,active -DisplayValue all -ExcludeReferenceLinks
            $Fields.user_name.value | Should -Be "$($script:Tag.ToLower()).user"
            @($Fields.PSObject.Properties).Count | Should -Be 2
        }

        It "Updates a user from the pipeline, and -WhatIf changes nothing" {
            (Get-SNOWUser -Sys_ID $script:User.sys_id | Set-SNOWUser -title 'Tester' -PassThru).title | Should -Be 'Tester'
            Set-SNOWUser -Sys_ID $script:User.sys_id -title 'Not set' -WhatIf
            (Get-SNOWUser -Sys_ID $script:User.sys_id).title | Should -Be 'Tester'
        }

        It "Replaces the user photo" {
            Set-SNOWUserPhoto -Sys_ID $script:User.sys_id -Filepath $script:PhotoPath
            @(Get-SNOWAttachment -Query "table_name=ZZ_YYsys_user^table_sys_id=$($script:User.sys_id)").Count | Should -Be 1
        }

        It "Manages groups and members" {
            $Group = New-SNOWUserGroup -name "$script:Tag group" -description 'e2e' -PassThru
            (Get-SNOWUserGroup -name "$script:Tag group").sys_id | Should -Be $Group.sys_id
            (Set-SNOWUserGroup -Sys_ID $Group.sys_id -description 'changed' -PassThru).description | Should -Be 'changed'
            $Member = New-SNOWUserGroupMember -group $Group.sys_id -Properties @{ user = $script:User.sys_id } -PassThru
            @(Get-SNOWUserGroupMember -group $Group.sys_id).Count | Should -Be 1
            Remove-SNOWUserGroupMember -Sys_ID $Member.sys_id
            @(Get-SNOWUserGroupMember -group $Group.sys_id).Count | Should -Be 0
            Remove-SNOWUserGroup -Sys_ID $Group.sys_id
            Get-SNOWUserGroup -name "$script:Tag group" | Should -BeNullOrEmpty
        }

        It "Manages locations and departments" {
            $Location = New-SNOWLocation -name "$script:Tag location" -city 'Leeds' -PassThru
            (Set-SNOWLocation -Sys_ID $Location.sys_id -city 'York' -PassThru).city | Should -Be 'York'
            Remove-SNOWLocation -Sys_ID $Location.sys_id
            Get-SNOWLocation -name "$script:Tag location" | Should -BeNullOrEmpty

            $Department = New-SNOWDepartment -name "$script:Tag department" -PassThru
            (Set-SNOWDepartment -Sys_ID $Department.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            Remove-SNOWDepartment -Sys_ID $Department.sys_id
            Get-SNOWDepartment -name "$script:Tag department" | Should -BeNullOrEmpty
        }

        It "Manages incidents, including -Query combined with field parameters" {
            $script:Incident = New-SNOWIncident -short_description "$script:Tag incident" -caller_id $script:User.sys_id -urgency 3 -PassThru
            $script:Incident.number | Should -BeLike 'INC*'
            @(Get-SNOWIncident -Query "urgency=3^ORurgency=2" -short_description "$script:Tag incident").Count | Should -Be 1
            (Get-SNOWIncident -Sys_ID $script:Incident.sys_id -DisplayValue true).urgency | Should -BeLike '*Low*'
            (Get-SNOWIncident -Sys_ID $script:Incident.sys_id | Set-SNOWIncident -urgency 2 -work_notes 'e2e' -PassThru).urgency | Should -Be '2'
        }

        It "Manages problems, tasks, change requests and change tasks" {
            $Problem = New-SNOWProblem -short_description "$script:Tag problem" -PassThru
            (Set-SNOWProblem -Sys_ID $Problem.sys_id -description 'x' -PassThru).description | Should -Be 'x'

            $Task = New-SNOWTask -short_description "$script:Tag task" -PassThru
            (Get-SNOWTask -Sys_ID $Task.sys_id).sys_id | Should -Be $Task.sys_id
            (Set-SNOWTask -Sys_ID $Task.sys_id -description 'x' -PassThru).description | Should -Be 'x'

            $Change = New-SNOWChangeRequest -short_description "$script:Tag change" -type normal -PassThru
            (Set-SNOWChangeRequest -Sys_ID $Change.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            $ChangeTask = New-SNOWChangeTask -change_request $Change.sys_id -short_description "$script:Tag ctask" -PassThru
            (Set-SNOWChangeTask -Sys_ID $ChangeTask.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            Remove-SNOWChangeTask -Sys_ID $ChangeTask.sys_id
            Get-SNOWChangeTask -Sys_ID $ChangeTask.sys_id -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Manages service catalog request records" {
            $Request = New-SNOWSCRequest -short_description "$script:Tag request" -requested_for $script:User.sys_id -PassThru
            $Item = New-SNOWSCRequestedItem -request $Request.sys_id -short_description "$script:Tag ritm" -PassThru
            $Task = New-SNOWSCTask -request_item $Item.sys_id -short_description "$script:Tag sctask" -PassThru
            (Set-SNOWSCRequest -Sys_ID $Request.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            (Set-SNOWSCRequestedItem -Sys_ID $Item.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            (Set-SNOWSCTask -Sys_ID $Task.sys_id -description 'x' -PassThru).description | Should -Be 'x'
            @(Get-SNOWSCTask -Query "number=$($Task.number)").Count | Should -Be 1
        }

        It "Manages configuration items" {
            $CI = New-SNOWCMDBCI -name "$script:Tag ci" -PassThru
            (Get-SNOWCMDBCI -name "$script:Tag ci").sys_id | Should -Be $CI.sys_id
            (Set-SNOWCMDBCI -Sys_ID $CI.sys_id -short_description 'x' -PassThru).short_description | Should -Be 'x'
        }

        It "Manages any table with the generic commands, removing from the pipeline" {
            $Object = New-SNOWObject -Table incident -Properties @{ short_description = "$script:Tag object" } -PassThru
            (Set-SNOWObject -Table incident -Sys_ID $Object.sys_id -Properties @{ description = 'x' } -PassThru).description | Should -Be 'x'
            Get-SNOWObject -Table incident -Sys_ID $Object.sys_id | Remove-SNOWObject
            Get-SNOWObject -Table incident -Sys_ID $Object.sys_id -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Reads approvals" {
            Get-SNOWApprover -Limit 2 | Should -Not -BeNullOrEmpty
            { Get-SNOWApprovalGroup -Limit 2 } | Should -Not -Throw
        }

        It "Paginates without repeating or skipping records" {
            Set-SNOWPagination -Limit 50
            try{
                $Roles = Get-SNOWObject -Table sys_user_role -Fields sys_id
                @($Roles.sys_id | Sort-Object -Unique).Count | Should -Be @($Roles).Count
                @(Get-SNOWObject -Table sys_user_role -Fields sys_id -Limit 120).Count | Should -Be 120
                @(Get-SNOWObject -Table sys_user_role -Fields sys_id -Limit 5 -Offset 10).Count | Should -Be 5
                #? Compared with a single page rather than the Aggregate API count, which includes records the Table API does not return
                Set-SNOWPagination -Limit 10000
                @($Roles.sys_id | Sort-Object) | Should -Be @((Get-SNOWObject -Table sys_user_role -Fields sys_id).sys_id | Sort-Object)
            }finally{
                Set-SNOWPagination -Limit 1000
            }
        }

        It "Returns statistics" {
            @(Get-SNOWStatistic -Table incident -Count -GroupBy priority).Count | Should -BeGreaterThan 1
        }

        It "Reads inherited roles" {
            Get-SNOWUser -user_name admin | Get-SNOWUserRoleInheritance | Should -Not -BeNullOrEmpty
        }
    }

    Context "Attachment API" {
        BeforeAll {
            $script:TextFile = Join-Path $TestDrive "E2E test & #1+ Zoë.txt"
            [System.IO.File]::WriteAllText($script:TextFile, 'hello e2e')
            $script:BinaryFile = Join-Path $TestDrive "blob.bin"
            $Bytes = [byte[]]::new(5000); (New-Object System.Random 1).NextBytes($Bytes)
            [System.IO.File]::WriteAllBytes($script:BinaryFile, $Bytes)
        }

        It "Uploads text and binary files" {
            $script:TextAttachment = New-SNOWAttachment -File $script:TextFile -Sys_ID $script:Incident.sys_id -Sys_Class_Name incident -PassThru
            $script:TextAttachment.file_name | Should -Be 'E2E test & #1+ Zoë.txt'
            $script:BinaryAttachment = New-SNOWAttachment -File $script:BinaryFile -Sys_ID $script:Incident.sys_id -Sys_Class_Name incident -AttachedFilename 'renamed.bin' -PassThru
            $script:BinaryAttachment.file_name | Should -Be 'renamed.bin'
            @($script:Incident | Get-SNOWAttachment).Count | Should -Be 2
        }

        It "Downloads content without changing it" {
            "$((Get-SNOWAttachment -Sys_ID $script:TextAttachment.sys_id -PassThru).content)".Trim() | Should -Be 'hello e2e'
            $Content = (Get-SNOWAttachment -Sys_ID $script:BinaryAttachment.sys_id -PassThru).content
            $Content -is [byte[]] | Should -BeTrue
            [System.Linq.Enumerable]::SequenceEqual([byte[]]$Content, [System.IO.File]::ReadAllBytes($script:BinaryFile)) | Should -BeTrue
            $Destination = Join-Path $TestDrive "download"
            Get-SNOWAttachment -Sys_ID $script:TextAttachment.sys_id -OutputDestination $Destination -Force | Out-Null
            Test-Path (Join-Path $Destination 'E2E test & #1+ Zoë.txt') | Should -BeTrue
        }

        It "Renames attachments" {
            Rename-SNOWAttachment -Sys_ID $script:BinaryAttachment.sys_id -NewName 'renamed2.bin'
            (Get-SNOWAttachment -Sys_ID $script:BinaryAttachment.sys_id).file_name | Should -Be 'renamed2.bin'
        }

        It "Manages attachment attributes" {
            New-SNOWAttachmentAttribute -Sys_ID $script:TextAttachment.sys_id -Key 'e2ekey' -Value 'v1'
            Set-SNOWAttachmentAttribute -Sys_ID $script:TextAttachment.sys_id -Key 'e2ekey' -Value 'v2'
            (Get-SNOWAttachmentAttribute -Sys_ID $script:TextAttachment.sys_id -Key 'e2ekey').value | Should -Be 'v2'
            Remove-SNOWAttachmentAttribute -Sys_ID $script:TextAttachment.sys_id -All
            Get-SNOWAttachmentAttribute -Sys_ID $script:TextAttachment.sys_id -ErrorAction SilentlyContinue | Where-Object { $_.key -eq 'e2ekey' } | Should -BeNullOrEmpty
        }

        It "Removes attachments from the pipeline" {
            $script:Incident | Get-SNOWAttachment | Remove-SNOWAttachment
            $script:Incident | Get-SNOWAttachment | Should -BeNullOrEmpty
        }
    }

    Context "Batch API" {
        It "Runs commands in a script block, with local variables" {
            $Description = 'from a local variable'
            Invoke-SNOWBatch -ScriptBlock { 1..3 | ForEach-Object { New-SNOWIncident -short_description "$script:Tag batch $_" -description $Description } } | Out-Null
            @(Get-SNOWIncident -Query "short_descriptionSTARTSWITH$script:Tag batch^description=$Description").Count | Should -Be 3
        }

        It "Runs prepared requests in parallel" {
            $Requests = 1..4 | ForEach-Object { New-SNOWIncident -short_description "$script:Tag parallel $_" -AsBatchRequest }
            Invoke-SNOWBatch -Requests $Requests -Parallel -BatchSize 2 -Threads 2 | Out-Null
            @(Get-SNOWIncident -Query "short_descriptionSTARTSWITH$script:Tag parallel").Count | Should -Be 4
        }

        It "Removes records in a batch" {
            $Incidents = Get-SNOWIncident -Query "short_descriptionSTARTSWITH$script:Tag parallel"
            Invoke-SNOWBatch -ScriptBlock { $Incidents | ForEach-Object { Remove-SNOWObject -Table incident -Sys_ID $_.sys_id } } | Out-Null
            Get-SNOWIncident -Query "short_descriptionSTARTSWITH$script:Tag parallel" | Should -BeNullOrEmpty
        }

        It "Reports a failed request in a batch" {
            Invoke-SNOWBatch -ScriptBlock { Set-SNOWIncident -Sys_ID '00000000000000000000000000000000' -description 'x' } -ErrorVariable BatchError -ErrorAction SilentlyContinue | Out-Null
            "$BatchError" | Should -BeLike "*failed with status 404*"
        }

        It "Sends nothing with -WhatIf" {
            Invoke-SNOWBatch -ScriptBlock { New-SNOWIncident -short_description "$script:Tag whatif" } -WhatIf
            Get-SNOWIncident -short_description "$script:Tag whatif" | Should -BeNullOrEmpty
        }
    }

    Context "Import Set API" {
        AfterAll {
            Remove-E2ERecord -Table sys_user -Query "user_nameSTARTSWITH$($script:Tag.ToLower()).imp"
        }

        It "Imports a single record (synchronous transform)" {
            $Import = New-SNOWImport -Table imp_user -Properties @{ user_id = "$($script:Tag.ToLower()).imp1"; first_name = 'Imp'; last_name = 'Zoë'; email = "$($script:Tag.ToLower()).imp1@example.com" }
            $Import.result.status | Should -Contain 'inserted'
            (Get-SNOWUser -user_name "$($script:Tag.ToLower()).imp1").last_name | Should -Be 'Zoë'
            $Staging = Get-SNOWObject -Table imp_user -Query "user_id=$($script:Tag.ToLower()).imp1" -Fields sys_id -Limit 1
            (Get-SNOWImport -Table imp_user -Sys_ID $Staging.sys_id).import_set | Should -Not -BeNullOrEmpty
        }

        It "Imports multiple records (asynchronous transform, keys are column labels)" {
            $Import = New-SNOWImport -Table imp_user -Records @(
                @{ 'User ID' = "$($script:Tag.ToLower()).imp2"; 'First name' = 'M2'; 'Last name' = 'Multi'; 'Email' = "$($script:Tag.ToLower()).imp2@example.com" }
                @{ 'User ID' = "$($script:Tag.ToLower()).imp3"; 'First name' = 'M3'; 'Last name' = 'Multi'; 'Email' = "$($script:Tag.ToLower()).imp3@example.com" }
            )
            $Import.import_set_id | Should -Not -BeNullOrEmpty
            $Deadline = (Get-Date).AddMinutes(3)
            do{
                Start-Sleep -Seconds 10
                $Users = @(Get-SNOWUser -Query "user_nameSTARTSWITH$($script:Tag.ToLower()).imp^last_name=Multi" -Fields sys_id)
            }until($Users.Count -eq 2 -or (Get-Date) -gt $Deadline)
            $State = (Get-SNOWObject -Table sys_import_set -Sys_ID $Import.import_set_id -Fields state).state
            $Users.Count | Should -Be 2 -Because "the import set should be transformed by the Import Set Transformer job within a few minutes (import set state: $State)"
        }
    }

    Context "Email API" {
        It "Sends an email linked to a record and reads it back" {
            $Email = Send-SNOWEmail -To 'nobody@example.com' -Cc 'cc@example.com' -Subject "$script:Tag Zoë" -Body '<b>hi</b> Müller' -BodyAsHtml -Table incident -Sys_ID $script:Incident.sys_id -Importance high -PassThru
            $Email.id | Should -Not -BeNullOrEmpty
            (Get-SNOWEmail -Sys_ID $Email.id -Fields subject,importance).subject | Should -Be "$script:Tag Zoë"
        }
    }

    Context "Service Catalog API" {
        BeforeAll {
            $script:Laptop = (Get-SNOWSCItem -name 'Standard Laptop' -Fields sys_id -Limit 1).sys_id
            Invoke-SNOWSCCart -Empty -ErrorAction SilentlyContinue | Out-Null
        }

        AfterAll {
            Invoke-SNOWSCCart -Empty -ErrorAction SilentlyContinue | Out-Null
            if($script:User){
                foreach($Table in 'sc_task','sc_req_item','sc_request'){
                    $Field = if($Table -eq 'sc_request'){ 'requested_for' }elseif($Table -eq 'sc_req_item'){ 'request.requested_for' }else{ 'request_item.request.requested_for' }
                    Remove-E2ERecord -Table $Table -Query "$Field=$($script:User.sys_id)"
                }
            }
        }

        It "Reads catalogs, categories and items" {
            $Catalog = @(Get-SNOWSCCatalog)[0]
            $Catalog.sys_id | Should -Not -BeNullOrEmpty
            Get-SNOWSCCategory -Catalog $Catalog.sys_id -Limit 2 | Should -Not -BeNullOrEmpty
            Get-SNOWSCCatalogItem -Text 'laptop' -Limit 2 | Should -Not -BeNullOrEmpty
            Get-SNOWSCCatalogItem -Type record_producer -Limit 2 | Should -Not -BeNullOrEmpty
        }

        It "Adds, updates and removes cart items" {
            if(-not $script:Laptop){ Set-ItResult -Skipped -Because "the Standard Laptop demo item is not on the instance" }
            New-SNOWSCCartItem -Sys_ID $script:Laptop -Quantity 1 | Out-Null
            $CartItem = @((Get-SNOWSCCart).items)[0]
            $CartItem.cart_item_id | Should -Not -BeNullOrEmpty
            Set-SNOWSCCartItem -Cart_Item_ID $CartItem.cart_item_id -Quantity 2 | Out-Null
            (@((Get-SNOWSCCart).items) | Where-Object cart_item_id -eq $CartItem.cart_item_id).quantity | Should -Be 2
            Get-SNOWSCCart | Select-Object -ExpandProperty items | Remove-SNOWSCCartItem
            (Get-SNOWSCCart).items | Should -BeNullOrEmpty
        }

        It "Orders an item for a user, then reads and sets its variables" {
            if(-not $script:Laptop){ Set-ItResult -Skipped -Because "the Standard Laptop demo item is not on the instance" }
            $Order = New-SNOWSCOrder -Sys_ID $script:Laptop -Properties @{ Additional_software_requirements = "$script:Tag ritm" } -RequestedFor $script:User.sys_id -PassThru
            $Order.request_number | Should -BeLike 'REQ*'
            $RITM = Get-SNOWSCRequestedItem -Query "request.number=$($Order.request_number)" -Limit 1
            (Get-SNOWRITMVariableSet -Number $RITM.number).Additional_software_requirements | Should -Be "$script:Tag ritm"
            Set-SNOWRITMVariable -Number $RITM.number -Name Additional_software_requirements -Value 'changed Müller'
            ($RITM | Get-SNOWRITMVariableSet).Additional_software_requirements | Should -Be 'changed Müller'
        }

        It "Checks delegation" {
            if(-not $script:Laptop){ Set-ItResult -Skipped -Because "the Standard Laptop demo item is not on the instance" }
            Test-SNOWSCItemDelegation -Sys_ID $script:Laptop -User $script:User.sys_id | Should -BeOfType [bool]
        }
    }

    Context "Change Management API" {
        BeforeAll {
            $script:CI = (Get-SNOWObject -Table cmdb_ci_server -Fields sys_id -Limit 1).sys_id
        }

        It "Creates, reads and updates a normal change" {
            $Change = New-SNOWChange -Type normal -Properties @{ short_description = "$script:Tag normal Zoë"; description = 'Müller' } -PassThru
            $script:ChangeID = Get-Value $Change.sys_id
            $script:ChangeID | Should -Not -BeNullOrEmpty
            (Get-SNOWChangeRequest -Sys_ID $script:ChangeID).description | Should -Be 'Müller'
            Get-SNOWChange -Sys_ID $script:ChangeID -Type normal | Should -Not -BeNullOrEmpty
            Set-SNOWChange -Sys_ID $script:ChangeID -Properties @{ description = 'updated' } | Out-Null
            (Get-SNOWChangeRequest -Sys_ID $script:ChangeID).description | Should -Be 'updated'
            Get-SNOWChangeState -Sys_ID $script:ChangeID | Should -Not -BeNullOrEmpty
        }

        It "Creates a change from a model" {
            $Change = New-SNOWChange -Model 'Normal' -Properties @{ short_description = "$script:Tag model" } -PassThru
            Get-Value $Change.sys_id | Should -Not -BeNullOrEmpty
        }

        It "Associates a CI and calculates risk" {
            if(-not $script:CI){ Set-ItResult -Skipped -Because "there are no servers in the CMDB" }
            Add-SNOWChangeCI -Sys_ID $script:ChangeID -AssociationType affected -CI $script:CI -Wait | Out-Null
            Get-SNOWChangeCI -Sys_ID $script:ChangeID -AssociationType affected | Should -Not -BeNullOrEmpty
            { Update-SNOWChangeRisk -Sys_ID $script:ChangeID } | Should -Not -Throw
        }

        It "Removes a change" {
            $Change = New-SNOWChange -Type emergency -Properties @{ short_description = "$script:Tag emergency" } -PassThru
            Remove-SNOWChange -Sys_ID (Get-Value $Change.sys_id)
            Get-SNOWChangeRequest -Sys_ID (Get-Value $Change.sys_id) -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }
    }

    Context "CMDB Instance and Identification and Reconciliation APIs" {
        AfterAll {
            Remove-E2ERecord -Table cmdb_ci -Query "nameSTARTSWITH$($script:Tag.ToLower())"
        }

        It "Reads class metadata" {
            (Get-SNOWCMDBMeta -ClassName cmdb_ci_linux_server).attributes.element | Should -Contain 'name'
        }

        It "Creates, updates and relates CIs" {
            $First = New-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Source 'ServiceNow' -Attributes @{ name = "$($script:Tag.ToLower())-a"; ip_address = '10.9.9.1' } -PassThru
            $FirstID = $First.attributes.sys_id
            $FirstID | Should -Not -BeNullOrEmpty
            $Second = New-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Source 'ServiceNow' -Attributes @{ name = "$($script:Tag.ToLower())-b" } -PassThru
            $SecondID = $Second.attributes.sys_id

            Set-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Sys_ID $FirstID -Source 'ServiceNow' -Attributes @{ short_description = 'patched' } | Out-Null
            $Read = Get-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Sys_ID $FirstID
            $Read.attributes.short_description | Should -Be 'patched'
            $Read.attributes.ip_address | Should -Be '10.9.9.1'

            $RelationType = (Get-SNOWObject -Table cmdb_rel_type -Query 'name=Runs on::Runs' -Fields sys_id -Limit 1).sys_id
            New-SNOWCMDBRelation -ClassName cmdb_ci_linux_server -Sys_ID $FirstID -Source 'ServiceNow' -OutboundRelations @{ target = $SecondID; type = $RelationType } | Out-Null
            $Relation = (Get-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Sys_ID $FirstID).outbound_relations | Where-Object { $_.target.value -eq $SecondID }
            $Relation | Should -Not -BeNullOrEmpty
            Remove-SNOWCMDBRelation -ClassName cmdb_ci_linux_server -Sys_ID $FirstID -Relation_Sys_ID $Relation.sys_id
            (Get-SNOWCMDBInstance -ClassName cmdb_ci_linux_server -Sys_ID $FirstID).outbound_relations | Where-Object { $_.sys_id -eq $Relation.sys_id } | Should -BeNullOrEmpty
        }

        It "Identifies and reconciles CIs, and -Simulate commits nothing" {
            $Items = @(@{ className = 'cmdb_ci_linux_server'; values = @{ name = "$($script:Tag.ToLower())-ire"; serial_number = "SN$script:Tag" } })
            (Invoke-SNOWIdentifyReconcile -DataSource ServiceNow -Items $Items -Simulate).items[0].operation | Should -Be 'INSERT'
            Get-SNOWCMDBCI -name "$($script:Tag.ToLower())-ire" | Should -BeNullOrEmpty
            (Invoke-SNOWIdentifyReconcile -DataSource ServiceNow -Items $Items).items[0].operation | Should -Be 'INSERT'
            Get-SNOWCMDBCI -name "$($script:Tag.ToLower())-ire" | Should -Not -BeNullOrEmpty
        }
    }

    Context "Knowledge API" {
        It "Searches articles" {
            $Articles = Get-SNOWKnowledgeArticle -Limit 2 -ErrorVariable KnowledgeError -ErrorAction SilentlyContinue
            if("$KnowledgeError" -like '*may not be available*'){ Set-ItResult -Skipped -Because "the Knowledge API plugin (sn_km_api) is not active" }
            $KnowledgeError | Should -BeNullOrEmpty
            $Articles | Should -Not -BeNullOrEmpty
        }
    }
}
