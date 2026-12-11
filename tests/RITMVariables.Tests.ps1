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

        #Get mock data
        $RITMVariableSetResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Get-SNOWRITMVariableSet.xml"
        $GetRITMResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Get-SNOWRITMVariableSet_Number_GetRITM.xml"
        $SingleRITMVariableResponse = Import-Clixml "$PSScriptRoot\MockedResponses\Set-SNOWRITMVariable_ReturnedVariable.xml"
        

        #Lookups by number or with a small -limit are single (RestMethod) calls, larger lookups paginate (WebRequest)
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_req_item*" -and $UseRestMethod.IsPresent} -MockWith {
            [PSCustomObject]@{ result = ($GetRITMResponse.Content | ConvertFrom-Json).result }
        }
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_item_option_mtom*"} -MockWith {
            $RITMVariableSetResponse
        }
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_item_option_mtom*sc_item_option.item_option_new.name%3D*" -and $UseRestMethod.IsPresent} -MockWith {
            [PSCustomObject]@{ result = ($SingleRITMVariableResponse.Content | ConvertFrom-Json).result }
        }
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_item_option/*" -and $METHOD -eq "PATCH" -and $UseRestMethod.IsPresent} -MockWith {}    
    }

    Describe "Get-SNOWRITMVariableSet" {
        It "Should return variables [-number]" {
            $Output = Get-SNOWRITMVariableSet -number "RITM0010001"
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-Member -MemberType NoteProperty).Name | Should -Contain "number"
            ($Output | Get-Member -MemberType NoteProperty).Count | Should -BeGreaterThan 1
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2
        }

        It "Should return variables [-sys_id]" {
            $Output = Get-SNOWRITMVariableSet -Sys_Id "a07e6bd947616110d3e5fa8bd36d4339"
            $Output | Should -BeOfType PSCustomObject
            ($Output | Get-Member -MemberType NoteProperty).Name | Should -Contain "sys_id"
            ($Output | Get-Member -MemberType NoteProperty).Count | Should -BeGreaterThan 1
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
        }

        It "Should process multiple piped objects" {
            $PipedInput = @(
                [PSCustomObject]@{sys_id = "38cb1cda01654af48b55944a7a81eeef"}
                [PSCustomObject]@{sys_id = "1c14ebfc14c648d380f09f65d09a2f6d"}
                [PSCustomObject]@{sys_id = "895b0ff452624dbb8f4346d94327029f"}
                [PSCustomObject]@{sys_id = "186632a276f04240b809fd7f9df0321c"}
            )
            $Output = $PipedInput | Get-SNOWRITMVariableSet
            $Output.count | Should -Be 4
            Should -Invoke Invoke-SNOWWebRequest -Exactly 4
        }
    }

    Describe "Get-SNOWRITMVariableSet edge cases" {
        BeforeAll {
            $RitmID = "a07e6bd947616110d3e5fa8bd36d4339"
            function New-Variable($Name, $Value, $Label){
                [PSCustomObject]@{
                    'sc_item_option.item_option_new.name' = $Name
                    'sc_item_option.item_option_new'      = $Label
                    'sc_item_option.value'                = $Value
                }
            }
        }

        It "Should suffix duplicate variable names instead of failing" {
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith {
                New-Variable "requested_for" "user1" "Requested for"
                New-Variable "requested_for" "user2" "Requested for (manager)"
                New-Variable "requested_for" "user3" "Requested for (other)"
                New-Variable "" "ignored" "Label only"
            }
            $Output = Get-SNOWRITMVariableSet -Sys_Id $RitmID -WarningVariable Warnings -WarningAction SilentlyContinue
            $Output.requested_for | Should -Be "user1"
            $Output.requested_for_2 | Should -Be "user2"
            $Output.requested_for_3 | Should -Be "user3"
            $Output.sys_id | Should -Be $RitmID
            $Warnings | Should -HaveCount 2
        }

        It "Should not overwrite the sys_id/number identifier if a variable has the same name" {
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith { New-Variable "sys_id" "variable value" "Sys ID" }
            $Output = Get-SNOWRITMVariableSet -Sys_Id $RitmID -WarningAction SilentlyContinue
            $Output.sys_id | Should -Be $RitmID
            $Output.sys_id_2 | Should -Be "variable value"
        }

        It "Should return multi-row variable sets as an array of rows with -IncludeMultiRow" {
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith { New-Variable "business_purpose" "Testing" "Business purpose" }
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' } -MockWith {
                foreach($Row in @(
                    @{ row = "r1"; server = "lnx01"; ip = "10.0.0.1" }
                    @{ row = "r2"; server = "lnx02"; ip = "10.0.0.2" }
                )){
                    [PSCustomObject]@{ 'variable_set.internal_name' = "server_list"; row_index = $Row.row; 'item_option_new.name' = "server"; value = $Row.server }
                    [PSCustomObject]@{ 'variable_set.internal_name' = "server_list"; row_index = $Row.row; 'item_option_new.name' = "ip"; value = $Row.ip }
                }
                [PSCustomObject]@{ 'variable_set.internal_name' = "contacts"; row_index = "r3"; 'item_option_new.name' = "email"; value = "a@b.com" }
            }
            $Output = Get-SNOWRITMVariableSet -Sys_Id $RitmID -IncludeMultiRow
            $Output.business_purpose | Should -Be "Testing"
            $Output.server_list | Should -HaveCount 2
            $Output.server_list[1].server | Should -Be "lnx02"
            $Output.server_list[1].ip | Should -Be "10.0.0.2"
            @($Output.contacts) | Should -HaveCount 1
            $Output.contacts[0].email | Should -Be "a@b.com"
            Should -Invoke Get-SNOWObject -Exactly 1 -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' -and $Query -eq "parent_id=$RitmID^ORDERBYrow_index" }
        }

        It "Should not query multi-row variable sets by default" {
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith { New-Variable "business_purpose" "Testing" "Business purpose" }
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' } -MockWith { }
            Get-SNOWRITMVariableSet -Sys_Id $RitmID | Out-Null
            Should -Invoke Get-SNOWObject -Exactly 0 -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' }
        }
    }

    Describe "Set-SNOWRITMVariable" {
        BeforeAll {
            $VariableLookup = {$URI -like "*table/sc_item_option_mtom*sc_item_option.item_option_new.name%3Dbusiness_purpose*sysparm_limit=1" -and $UseRestMethod.IsPresent}
            $VariableUpdate = {$URI -like "*table/sc_item_option/*" -and $METHOD -eq "PATCH" -and $UseRestMethod.IsPresent}
        }

        It "Should update a RITM Variable [-number]" {
            $Output = Set-SNOWRITMVariable -number "RITM0010001" -Name "business_purpose" -Value "Test"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {$URI -like "*table/sc_req_item?number=RITM0010001*" -and $UseRestMethod.IsPresent}
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableLookup
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableUpdate
            Should -Invoke Invoke-SNOWWebRequest -Exactly 3
            $Output | Should -BeNullOrEmpty
        }
        It "Should update a RITM Variable [-sys_id]" {
            $Output = Set-SNOWRITMVariable -sys_id "a07e6bd947616110d3e5fa8bd36d4339" -Name "business_purpose" -Value "Test"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableLookup
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableUpdate
            Should -Invoke Invoke-SNOWWebRequest -Exactly 2
            $Output | Should -BeNullOrEmpty
        }
        It "Should accept a piped RITM" {
            [PSCustomObject]@{sys_id = "38cb1cda01654af48b55944a7a81eeef"} | Set-SNOWRITMVariable -Name "business_purpose" -Value "Test"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableLookup
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableUpdate
        }
        It "Should accept a piped RITM variable set" {
            Get-SNOWRITMVariableSet -Sys_Id "a07e6bd947616110d3e5fa8bd36d4339" | Set-SNOWRITMVariable -Name "business_purpose" -Value "Test"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {-not $UseRestMethod.IsPresent}
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableLookup
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter $VariableUpdate
        }
    }
}
