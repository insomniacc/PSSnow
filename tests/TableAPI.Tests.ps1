$ModulePath = Join-Path ($PSScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {
    
    BeforeDiscovery {
        $TableCommands = (Get-ChildItem "$ModulePath\Public\table\*" -include "*.ps1").BaseName | ? {$_ -NotLike "*-SNOWObject"}

        $TemplateCommands = @(
            @{
                CommandName = "Get-SNOWObject"
                ExpectedParameters = @('DisplayValue','ExcludeReferenceLinks','Fields','Limit','Offset','Query','RestrictDomain','Sys_ID','SysParmView','Table')
                Arguments = '-limit 1'
                ExpectsOutput = $true
            }
            @{
                CommandName = "Set-SNOWObject"
                ExpectedParameters = @('AsBatchRequest','InputDisplayValue','PassThru','Properties','Sys_ID','Table')
                Arguments = '-sys_id 02826bf03710200044e0bfc8bcbe5d3f -properties @{"key"="value"} -PassThru'
                ExpectsOutput = $true
            }
            @{
                CommandName = "New-SNOWObject"
                ExpectedParameters = @('AsBatchRequest','InputDisplayValue','PassThru','Properties','Table')
                Arguments = '-properties @{"key"="value"} -PassThru'
                ExpectsOutput = $true
            }
            @{
                CommandName = "Remove-SNOWObject"
                ExpectedParameters = @('RestrictDomain','Sys_ID','Table')
                Arguments = '-sys_id 02826bf03710200044e0bfc8bcbe5d3f -confirm:$false'
                ExpectsOutput = $false
            }
        )
    }

    BeforeAll {
        #Get mock data
        $WebRequestResponsePaged = Import-Clixml "$PSScriptRoot\MockedResponses\Invoke-WebRequest_Paged.xml"
        $WebRequestResponseNotPaged = Import-Clixml "$PSScriptRoot\MockedResponses\Invoke-WebRequest_NotPaged.xml"
        $RestMethodResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Invoke-RestMethod.xml"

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

    Describe "Invoke-SNOWTableREAD" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {
                $UseRestMethod.IsPresent
            } -MockWith { 
                $RestMethodResponse
            }

            Mock -CommandName Invoke-SNOWWebRequest -MockWith {
                $WebRequestResponsePaged
            }

            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*sysparm_offset=95' } -MockWith {
                $WebRequestResponseNotPaged
            }
        }

        It "Should paginate, trim, and return an exact number of records (While using limit)" {
            $Output = Invoke-SNOWTableREAD -Parameters @{Limit = 23} -Table "sys_user" -PaginationAmount 5
            $Output.count | Should -BeExactly 23
            Should -Invoke Invoke-SNOWWebRequest -Exactly 5
        }

        It "Should return all records (While omitting limit)" {
            $Output = Invoke-SNOWTableREAD -Parameters @{} -Table "sys_user" -PaginationAmount 5
            $Output.count | Should -BeExactly 100
            Should -Invoke Invoke-SNOWWebRequest -Exactly 20          
        }

        It "Should stop paginating at X-Total-Count even if a next link is always returned" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $WebRequestResponsePaged }
            $Output = Invoke-SNOWTableREAD -Parameters @{} -Table "sys_user" -PaginationAmount 100
            #X-Total-Count is 622 in the mocked response, so 7 pages of 100
            Should -Invoke Invoke-SNOWWebRequest -Exactly 7
            $Output.count | Should -BeExactly 35
        }

        It "Should fall back to the default page size if pagination is not set" {
            $Output = Invoke-SNOWTableREAD -Parameters @{} -Table "sys_user" -PaginationAmount 0
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*sysparm_limit=1000&sysparm_offset=0' } -Exactly 1
        }

        It "Should make a single call when looking up a record by number" {
            $Output = Invoke-SNOWTableREAD -Parameters @{number = 'SCTASK0010001'} -Table "sc_task"
            $Output | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent -and $URI -like '*`?number=SCTASK0010001&sysparm_limit=1000' } -Exactly 1
        }

        It "Should make a single call when looking up a record by sys_id" {
            $Output = Invoke-SNOWTableREAD -Parameters @{sys_id = '02826bf03710200044e0bfc8bcbe5d3f'} -Table "sys_user"
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent -and $URI -like '*/sys_user/02826bf03710200044e0bfc8bcbe5d3f?*' } -Exactly 1
        }

        It "Should include `$false boolean filters" {
            $Output = Invoke-SNOWTableREAD -Parameters @{active = $false; limit = 1} -Table "sys_user"
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*`?active=false&sysparm_query=ORDERBYsys_id&sysparm_limit=1&sysparm_offset=0' } -Exactly 1
        }

        It "Should return a page with a single record" {
            $Record = @(($WebRequestResponseNotPaged.Content | ConvertFrom-Json).result)[0]
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ Content = (@{ result = @($Record) } | ConvertTo-Json -Depth 5); Headers = @{} } }
            $Output = Invoke-SNOWTableREAD -Parameters @{limit = 1} -Table "sys_user"
            @($Output).Count | Should -Be 1
            $Output.sys_id | Should -Be $Record.sys_id
        }

        It "Should request another page when SNOW returns fewer records than the limit (records hidden by ACLs)" {
            #The first page of 5 has 2 records the user cannot read, so a second page is needed to reach the limit
            $Records = @(($WebRequestResponsePaged.Content | ConvertFrom-Json).result)
            $FirstPage = [PSCustomObject]@{ Content = (@{ result = $Records[0..2] } | ConvertTo-Json -Depth 5); Headers = $WebRequestResponsePaged.Headers }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*sysparm_offset=0' } -MockWith { $FirstPage }
            $Output = Invoke-SNOWTableREAD -Parameters @{limit = 5} -Table "sys_user"
            @($Output).Count | Should -Be 5
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*sysparm_limit=5&sysparm_offset=5' }
        }

        It "Should request a page again at half the size when the JSON cannot be read" {
            $Truncated = [PSCustomObject]@{ Content = '{"result":[{"sys_id":"1"'; Headers = $WebRequestResponsePaged.Headers }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*sysparm_limit=1000&*' } -MockWith { $Truncated }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*sysparm_limit=500&*' } -MockWith { $WebRequestResponseNotPaged }
            $Output = Invoke-SNOWTableREAD -Parameters @{} -Table "sys_user" -WarningVariable PageWarning -WarningAction SilentlyContinue
            @($Output).Count | Should -Be 5
            "$PageWarning" | Should -BeLike "*requesting it again with 500 records per page*"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*sysparm_limit=500&sysparm_offset=0' }
        }

        It "Should write an error when the JSON still cannot be read at the minimum page size" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ Content = '<html>Session expired</html>'; Headers = @{} } }
            $Output = Get-SNOWUser -ErrorVariable PageError -ErrorAction SilentlyContinue -WarningAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            @($PageError).Count | Should -Be 1
            $PageError[0].FullyQualifiedErrorId | Should -Be 'SNOWInvalidResponse,Get-SNOWUser'
            #1000, 500, 250, 125, 100
            Should -Invoke Invoke-SNOWWebRequest -Exactly 5
        }

        It "Should write an error when a single record lookup does not return JSON" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent } -MockWith { '<html>Session expired</html>' }
            $Output = Get-SNOWUser -Sys_ID '02826bf03710200044e0bfc8bcbe5d3f' -ErrorVariable PageError -ErrorAction SilentlyContinue
            $Output | Should -BeNullOrEmpty
            $PageError[0].FullyQualifiedErrorId | Should -Be 'SNOWInvalidResponse,Get-SNOWUser'
        }

        It "Should send additional field parameters as name-value pairs alongside -query" {
            #An encoded query does not match display values (e.g state=Closed), name-value pairs do
            $Output = Invoke-SNOWTableREAD -Parameters @{query = 'active=true^ORDERBYname'; number = 'SCTASK0010001'} -Table "sc_task"
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*`?number=SCTASK0010001&sysparm_query=active%3Dtrue%5EORDERBYname&sysparm_limit=1000' } -Exactly 1
        }
    }

    Describe "Invoke-SNOWTableREAD ordering" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $UseRestMethod.IsPresent } -MockWith { $RestMethodResponse }
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $WebRequestResponseNotPaged }
        }

        It "Should order by sys_id when paginating without a query" {
            Invoke-SNOWTableREAD -Parameters @{} -Table "sys_user" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*?sysparm_query=ORDERBYsys_id&sysparm_limit=1000&sysparm_offset=0' }
        }

        It "Should append an order to a query without one when paginating" {
            Invoke-SNOWTableREAD -Parameters @{query = 'active=true'} -Table "sys_user" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*?sysparm_query=active%3Dtrue%5EORDERBYsys_id&*' }
        }

        It "Should keep a user defined order" {
            Invoke-SNOWTableREAD -Parameters @{query = 'active=true^ORDERBYDESCsys_created_on'} -Table "sys_user" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*?sysparm_query=active%3Dtrue%5EORDERBYDESCsys_created_on&*' -and $URI -notlike '*ORDERBYsys_id*' }
        }

        It "Should order a limit within the page size, as it may need more than one page" {
            Invoke-SNOWTableREAD -Parameters @{query = 'active=true'; limit = 5} -Table "sys_user" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*?sysparm_query=active%3Dtrue%5EORDERBYsys_id&sysparm_limit=5&sysparm_offset=0' }
        }

        It "Should keep name-value pair filters (display values are supported) and order them when paginating" {
            Invoke-SNOWTableREAD -Parameters @{state = 'Closed'} -Table "incident" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*incident?state=Closed&sysparm_query=ORDERBYsys_id&sysparm_limit=1000&sysparm_offset=0' }
        }

        It "Should combine name-value pair filters with -query when paginating" {
            Invoke-SNOWTableREAD -Parameters @{state = 'Closed'; query = 'priority=1'} -Table "incident" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*incident?state=Closed&sysparm_query=priority%3D1%5EORDERBYsys_id&sysparm_limit=1000&sysparm_offset=0' }
        }
    }

    Describe "ConvertTo-QueryString" {
        It "Should percent encode values as UTF-8" {
            ConvertTo-QueryString -BaseURL "api/now/v2/table/sys_user" -QueryParameters @{last_name = "M$([char]0xFC)ller & S$([char]0xF8)n"} |
                Should -BeExactly "api/now/v2/table/sys_user?last_name=M%C3%BCller%20%26%20S%C3%B8n"
        }

        It "Should keep `$false and 0, but skip empty values" {
            $Output = ConvertTo-QueryString -BaseURL "x" -QueryParameters ([ordered]@{a = $false; b = 0; c = ""; d = $null})
            $Output | Should -BeExactly "x?a=false&b=0"
        }

        It "Should return the base URL with an empty query when there are no parameters" {
            ConvertTo-QueryString -BaseURL "x" -QueryParameters @{} | Should -BeExactly "x"
        }
    }

    Describe "Error handling" {
        It "Should continue processing pipeline input after a failed record (non-terminating errors)" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/02826bf03710200044e0bfc8bcbe5d3f' } -MockWith { Write-Error "Operation Failed" }
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $RestMethodResponse }
            $Records = @(
                [PSCustomObject]@{ sys_id = "02826bf03710200044e0bfc8bcbe5d3f" }
                [PSCustomObject]@{ sys_id = "574ed78647e92110d3e5fa8bd36d437e" }
            )
            $Output = $Records | Set-SNOWUser -middle_name "thomas" -PassThru -ErrorVariable SetErrors -ErrorAction SilentlyContinue
            $SetErrors | Should -Not -BeNullOrEmpty
            @($Output).Count | Should -Be 1
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2
        }

        It "Should still stop on errors with -ErrorAction Stop" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { Write-Error "Operation Failed" }
            { Set-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -middle_name "thomas" -ErrorAction Stop } | Should -Throw "*Operation Failed*"
        }
    }

    Describe "User passwords" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { $RestMethodResponse }
        }

        It "Should accept a <Type> password and set sysparm_input_display_value" -ForEach @(
            @{ Type = "SecureString"; Password = (ConvertTo-SecureString "P@ssw0rd!" -AsPlainText -Force) }
            @{ Type = "string"; Password = "P@ssw0rd!" }
        ) {
            Set-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -user_password $Password
            New-SNOWUser -user_name "bruce.wayne" -user_password $Password
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2 -ParameterFilter {
                $URI -like '*sysparm_input_display_value=true' -and ($Body | ConvertFrom-Json).user_password -eq "P@ssw0rd!"
            }
        }

        It "Should reject other types" {
            { Set-SNOWUser -Sys_ID "02826bf03710200044e0bfc8bcbe5d3f" -user_password 12345 } | Should -Throw
        }
    }

    Describe "Set-SNOWPagination" {
        It "Should change the default pagination amount" {
            Set-SNOWPagination -Limit 250
            $Script:SNOWPaginationDefault | Should -Be 250
            Set-SNOWPagination -Limit 1000
        }

        It "Should reject values outside of 1-10000" {
            { Set-SNOWPagination -Limit 0 } | Should -Throw
        }
    }

    Describe "New-SNOWApprover" {
        BeforeAll {
            $TaskID = 'cfce22d247e56110d3e5fa8bd36d4355'
            $UserID = '62826bf03710200044e0bfc8bcbe5df1'
        }

        It "Should write an error and send nothing without -sysapproval" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { }
            New-SNOWApprover -approver $UserID -state requested -ErrorVariable ApproverError -ErrorAction SilentlyContinue
            @($ApproverError).Count | Should -Be 1
            $ApproverError[0].FullyQualifiedErrorId | Should -Be 'SNOWApproverNoTask,New-SNOWApprover'
            Should -Invoke -CommandName Invoke-SNOWWebRequest -Times 0 -Exactly
        }

        It "Should accept sysapproval in -Properties" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = 'a1'; sysapproval = @{ value = $TaskID }; approver = @{ value = $UserID } } } }
            New-SNOWApprover -Properties @{ sysapproval = $TaskID; approver = $UserID } -ErrorVariable ApproverError
            $ApproverError | Should -BeNullOrEmpty
            Should -Invoke -CommandName Invoke-SNOWWebRequest -Times 1 -Exactly -ParameterFilter { $Method -eq 'POST' -and $URI -like '*sysapproval_approver*' -and $Body -like "*$TaskID*" }
        }

        It "Should warn when ServiceNow does not save sysapproval and approver" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = 'a1'; sysapproval = ''; approver = '' } } }
            $Output = New-SNOWApprover -sysapproval $TaskID -approver $UserID -PassThru -WarningVariable ApproverWarning -WarningAction SilentlyContinue
            $Output.sys_id | Should -Be 'a1'
            @($ApproverWarning).Count | Should -Be 1
            "$ApproverWarning" | Should -BeLike "*did not save sysapproval and approver on approval a1*"
        }

        It "Should not warn when the fields were saved" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ sys_id = 'a1'; sysapproval = [PSCustomObject]@{ value = $TaskID }; approver = [PSCustomObject]@{ value = $UserID } } } }
            New-SNOWApprover -sysapproval $TaskID -approver $UserID -PassThru -WarningVariable ApproverWarning -WarningAction SilentlyContinue | Out-Null
            $ApproverWarning | Should -BeNullOrEmpty
        }

        It "Should not warn for a batch request" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { }
            $Output = New-SNOWApprover -sysapproval $TaskID -approver $UserID -AsBatchRequest -WarningVariable ApproverWarning -WarningAction SilentlyContinue
            $Output | Should -BeOfType Hashtable
            $ApproverWarning | Should -BeNullOrEmpty
        }
    }

    Describe "<CommandName>" -ForEach $TemplateCommands {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -in 'GET','PATCH','POST' } -MockWith { $WebRequestResponseNotPaged }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -in 'GET','PATCH','POST' -and $UseRestMethod.IsPresent } -MockWith { $RestMethodResponse }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'DELETE' } -MockWith { }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'DELETE' -and $UseRestMethod.IsPresent} -MockWith { }
        }

        BeforeEach {
            $Command = Get-Command $CommandName
        }

        It "Should have parameter <_>" -ForEach $ExpectedParameters {
            $_ | Should -BeIn $Command.Parameters.Keys
        }

        It "Should be an advanced function" {
            $Command.CmdletBinding | Should -Be $True
        }

        It "Should return output" -skip:($ExpectsOutput -eq $false) {
            $Scriptblock = [Scriptblock]::Create("$CommandName -table 'sys_user' $Arguments")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-member -MemberType NoteProperty).Name | Should -Contain 'sys_id'
        }
    }
    
    
    Describe "Function <_>" -ForEach $TableCommands.Where({$_ -like "Get-*"}) {
        BeforeAll {
            $CommandName = $_
            $Command = Get-Command -Name $CommandName

            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'GET' -and $UseRestMethod.IsPresent} -MockWith { $RestMethodResponse }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'GET' -and -not $UseRestMethod.IsPresent} -MockWith { $WebRequestResponseNotPaged }
        }

        It "Should inherit parameters from Get-SNOWObject" {
            $command.Definition | Should -BeLike "*DynamicParam*{*Import-DefaultParamSet*-TemplateFunction*Get-SNOWObject*}*"
        }

        It "Should use Invoke-SNOWTableREAD" {
            $command.Definition | Should -BeLike "*Invoke-SNOWTableREAD*"
        }

        It "Should return output with -limit 1" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -limit 1 $Table")
            $Output = $Scriptblock.Invoke()
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-member -membertype NoteProperty).Name | Should -Contain 'sys_id'        
        }
    }
    
    Describe "Function <_>" -ForEach $TableCommands.Where({$_ -like "Set-*"}) {
        BeforeAll {
            $CommandName = $_
            $Command = Get-Command -Name $CommandName

            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'PATCH' -and $UseRestMethod.IsPresent} -MockWith { $RestMethodResponse }
        }

        It "Should inherit parameters from Set-SNOWObject" {
            $command.Definition | Should -BeLike "*DynamicParam*{*Import-DefaultParamSet*-TemplateFunction*Set-SNOWObject*}*"
        }

        It "Should use Invoke-SNOWTableUPDATE" {
            $command.Definition | Should -BeLike "*Invoke-SNOWTableUPDATE*"
        }

        It "Should return output when updating a record with -PassThru" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -sys_id '574ed78647e92110d3e5fa8bd36d437e' -Properties @{'key'='value'} -PassThru $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-member -membertype NoteProperty).Name | Should -Contain 'sys_id'
        }

        It "Should return output when updating a record with -AsBatchRequest" {
            $ExpectedKeys = @('id','exclude_response_headers','method','body','url','headers') | Sort-Object

            $Scriptblock = [Scriptblock]::Create("$CommandName -sys_id '574ed78647e92110d3e5fa8bd36d437e' -Properties @{'key'='value'} -AsBatchRequest $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType Hashtable
            $Output.Keys | Sort-Object | Should -Be $ExpectedKeys
        }

        It "Should not return output when updating a record without -PassThru" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -sys_id '574ed78647e92110d3e5fa8bd36d437e' -Properties @{'key'='value'} $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -BeNullOrEmpty
        }
    }

    Describe "Function <_>" -ForEach $TableCommands.Where({$_ -like "New-*"}) {
        BeforeAll {
            $CommandName = $_
            $Command = Get-Command -Name $CommandName

            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'POST' -and $UseRestMethod.IsPresent } -MockWith { $RestMethodResponse }
            #New-SNOWApprover requires the task being approved
            $Properties = if($CommandName -eq 'New-SNOWApprover'){ "@{'key'='value';'sysapproval'='cfce22d247e56110d3e5fa8bd36d4355'} -WarningAction SilentlyContinue" }else{ "@{'key'='value'}" }
        }

        It "Should inherit parameters from New-SNOWObject" {
            $command.Definition | Should -BeLike "*DynamicParam*{*Import-DefaultParamSet*-TemplateFunction*New-SNOWObject*}*"
        }

        It "Should use Invoke-SNOWTableCREATE" {
            $command.Definition | Should -BeLike "*Invoke-SNOWTableCREATE*"
        }

        It "Should return output when creating a record with -PassThru" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -Properties $Properties -PassThru $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-member -membertype NoteProperty).Name | Should -Contain 'sys_id'
        }

        It "Should return output when creating a record with -AsBatchRequest" {
            $ExpectedKeys = @('id','exclude_response_headers','method','body','url','headers') | Sort-Object
            $Scriptblock = [Scriptblock]::Create("$CommandName -Properties $Properties -AsBatchRequest $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -Not -BeNullOrEmpty
            $Output | Should -BeOfType Hashtable
            $Output.Keys | Sort-Object | Should -Be $ExpectedKeys
        }

        It "Should not return output when creating a record without -PassThru" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -Properties $Properties $Table")
            $Output = $Scriptblock.Invoke()
            $Output | Should -BeNullOrEmpty
        }
    }

    Describe "Function <_>" -ForEach $TableCommands.Where({$_ -like "Remove-*"}) {
        BeforeAll {
            $CommandName = $_
            $Command = Get-Command -Name $CommandName

            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $Method -eq 'DELETE' -and $UseRestMethod.IsPresent} -MockWith { }
        }

        It "Should inherit parameters from Remove-SNOWObject" {
            $command.Definition | Should -BeLike "*DynamicParam*{*Import-DefaultParamSet*-TemplateFunction*Remove-SNOWObject*}*"
        }

        It "Should use Invoke-SNOWTableDELETE" {
            $command.Definition | Should -BeLike "*Invoke-SNOWTableDELETE*"
        }

        It "Should return no output when removing a record" {
            $Scriptblock = [Scriptblock]::Create("$CommandName -sys_id cfce22d247e56110d3e5fa8bd36d4355 -Confirm:`$false $Table")
            $Output = $Scriptblock.Invoke() 
            $Output | Should -BeNullOrEmpty
        }
    }
}