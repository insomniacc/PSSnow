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
        

        #Lookups by number or with a small -limit are single (RestMethod) calls, larger lookups paginate (WebRequest)
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_req_item*" -and $UseRestMethod.IsPresent} -MockWith {
            [PSCustomObject]@{ result = ($GetRITMResponse.Content | ConvertFrom-Json).result }
        }
        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter {$URI -like "*table/sc_item_option_mtom*"} -MockWith {
            $RITMVariableSetResponse
        }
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
            $RitmID = "a07e6bd947616110d3e5fa8bd36d4339"
            $SetID = "e84d3f3241411300964ff05369414e3e"
            function New-MTOM($Name, $Option, $SetName, $SetType){
                [PSCustomObject]@{
                    'sc_item_option'                                            = $Option
                    'sc_item_option.item_option_new'                            = "q_$Name"
                    'sc_item_option.item_option_new.name'                       = $Name
                    'sc_item_option.item_option_new.variable_set'               = if($SetName){ $SetID }else{ "" }
                    'sc_item_option.item_option_new.variable_set.internal_name' = "$SetName"
                    'sc_item_option.item_option_new.variable_set.type'          = "$SetType"
                }
            }
            $MultiRowColumns = {
                New-MTOM "device_type" "10000000000000000000000000000002" "devices" "one_to_many"
                New-MTOM "quantity" "10000000000000000000000000000003" "devices" "one_to_many"
            }
        }

        BeforeEach {
            Mock -CommandName Set-SNOWObject -MockWith {}
            Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' } -MockWith {
                [PSCustomObject]@{ sys_id = "20000000000000000000000000000001" }
                [PSCustomObject]@{ sys_id = "20000000000000000000000000000002" }
            }
            $Script:Calls = [System.Collections.ArrayList]@()
            Mock -CommandName New-SNOWObject -MockWith { [void]$Script:Calls.Add("new"); [PSCustomObject]@{ sys_id = "3{0:D31}" -f $Script:Calls.Count } }
            Mock -CommandName Remove-SNOWObject -MockWith { [void]$Script:Calls.Add("remove $Sys_ID") }
        }

        Context "Single variables" {
            BeforeEach {
                Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith { New-MTOM "business_purpose" "10000000000000000000000000000001" }
            }

            It "Should update a RITM Variable [-number]" {
                $Output = Set-SNOWRITMVariable -number "RITM0010001" -Name "business_purpose" -Value "Test"
                Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {$URI -like "*table/sc_req_item?number=RITM0010001*" -and $UseRestMethod.IsPresent}
                Should -Invoke Set-SNOWObject -Exactly 1 -ParameterFilter { $Table -eq 'sc_item_option' -and $Sys_ID -eq '10000000000000000000000000000001' -and $Properties.value -eq 'Test' }
                $Output | Should -BeNullOrEmpty
            }

            It "Should update a RITM Variable [-sys_id]" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "business_purpose" -Value "Test"
                Should -Invoke Get-SNOWObject -Exactly 1 -ParameterFilter { $Table -eq 'sc_item_option_mtom' -and $Query -like "request_item=$RitmID^sc_item_option.item_option_new.name=business_purpose^OR*" }
                Should -Invoke Set-SNOWObject -Exactly 1 -ParameterFilter { $Sys_ID -eq '10000000000000000000000000000001' -and $Properties.value -eq 'Test' }
            }

            It "Should accept a piped RITM" {
                [PSCustomObject]@{sys_id = "38cb1cda01654af48b55944a7a81eeef"} | Set-SNOWRITMVariable -Name "business_purpose" -Value "Test"
                Should -Invoke Set-SNOWObject -Exactly 1
            }

            It "Should accept a piped RITM variable set" {
                [PSCustomObject]@{sys_id = $RitmID; business_purpose = "Old"} | Set-SNOWRITMVariable -Name "business_purpose" -Value "Test"
                Should -Invoke Set-SNOWObject -Exactly 1 -ParameterFilter { $Sys_ID -eq '10000000000000000000000000000001' }
            }

            It "Should allow a variable to be cleared" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "business_purpose" -Value ""
                Should -Invoke Set-SNOWObject -Exactly 1 -ParameterFilter { $Properties.value -eq '' }
            }

            It "Should write an error for a variable that is not on the RITM" {
                Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith { }
                Set-SNOWRITMVariable -sys_id $RitmID -Name "missing" -Value "Test" -ErrorVariable VariableError -ErrorAction SilentlyContinue
                "$VariableError" | Should -Be "Unable to locate variable 'missing'"
                Should -Invoke Set-SNOWObject -Exactly 0
            }
        }

        Context "Multi-row variable sets" {
            BeforeEach {
                Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith $MultiRowColumns
            }

            It "Should not set a column of a multi-row variable set on its own" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "quantity" -Value "9" -ErrorVariable VariableError -ErrorAction SilentlyContinue
                $VariableError[0].FullyQualifiedErrorId | Should -Be 'SNOWMultiRowColumn,Set-SNOWRITMVariable'
                "$VariableError" | Should -BeLike "*-Name devices -Value*"
                Should -Invoke Set-SNOWObject -Exactly 0
                Should -Invoke New-SNOWObject -Exactly 0
            }

            It "Should update a variable that has the same name as a multi-row variable set column" {
                Mock -CommandName Get-SNOWObject -ParameterFilter { $Table -eq 'sc_item_option_mtom' } -MockWith {
                    New-MTOM "quantity" "10000000000000000000000000000003" "devices" "one_to_many"
                    New-MTOM "quantity" "10000000000000000000000000000004" "hardware" "one_to_one"
                }
                Set-SNOWRITMVariable -sys_id $RitmID -Name "quantity" -Value "9"
                Should -Invoke Set-SNOWObject -Exactly 1 -ParameterFilter { $Sys_ID -eq '10000000000000000000000000000004' }
            }

            It "Should add the new rows, then remove the existing rows" {
                $Rows = @(
                    @{ device_type = "iphone"; quantity = 2 }
                    [PSCustomObject]@{ device_type = "android" }
                )
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value $Rows
                Should -Invoke New-SNOWObject -Exactly 4
                Should -Invoke New-SNOWObject -Exactly 1 -ParameterFilter {
                    $Table -eq 'sc_multi_row_question_answer' -and $Properties.parent_id -eq $RitmID -and $Properties.parent_table_name -eq 'sc_req_item' -and
                    $Properties.variable_set -eq $SetID -and $Properties.item_option_new -eq 'q_quantity' -and $Properties.sc_item_option -eq '10000000000000000000000000000003' -and $Properties.value -eq '2'
                }
                #Columns left out of a row are empty
                Should -Invoke New-SNOWObject -Exactly 1 -ParameterFilter { $Properties.item_option_new -eq 'q_quantity' -and $Properties.value -eq '' }
                Should -Invoke Get-SNOWObject -Exactly 1 -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' -and $Query -eq "parent_id=$RitmID^variable_set=$SetID" }
                $Script:Calls | Should -Be @('new','new','new','new','remove 20000000000000000000000000000001','remove 20000000000000000000000000000002')
            }

            It "Should give each row its own row_index, in the order given" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @(@{ device_type = "a"; quantity = "1" }, @{ device_type = "b"; quantity = "2" })
                $Indexes = @{}
                Should -Invoke New-SNOWObject -Exactly 4 -ParameterFilter { $Indexes["$($Properties.value)$($Properties.item_option_new)"] = [long]$Properties.row_index; $true }
                $Indexes['aq_device_type'] | Should -Be $Indexes['1q_quantity']
                $Indexes['bq_device_type'] | Should -BeGreaterThan $Indexes['aq_device_type']
            }

            It "Should accept rows as JSON" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value '[{"device_type":"iphone","quantity":"3"}]'
                Should -Invoke New-SNOWObject -Exactly 2
                Should -Invoke New-SNOWObject -Exactly 1 -ParameterFilter { $Properties.item_option_new -eq 'q_quantity' -and $Properties.value -eq '3' }
            }

            It "Should write checkboxes as true or false" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @{ device_type = $true }
                Should -Invoke New-SNOWObject -Exactly 1 -ParameterFilter { $Properties.item_option_new -eq 'q_device_type' -and $Properties.value -ceq 'true' }
            }

            It "Should remove all rows when given an empty array" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @()
                Should -Invoke New-SNOWObject -Exactly 0
                Should -Invoke Remove-SNOWObject -Exactly 2
            }

            It "Should not change anything when a row has an unknown column" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @(@{ device_type = "iphone" }, @{ colour = "red" }) -ErrorVariable VariableError -ErrorAction SilentlyContinue
                $VariableError[0].FullyQualifiedErrorId | Should -Be 'SNOWMultiRowUnknownColumn,Set-SNOWRITMVariable'
                "$VariableError" | Should -BeLike "*no column 'colour'. Columns: device_type, quantity"
                Should -Invoke New-SNOWObject -Exactly 0
                Should -Invoke Remove-SNOWObject -Exactly 0
            }

            It "Should not change anything when the value is not rows" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value 'not json' -ErrorVariable VariableError -ErrorAction SilentlyContinue
                $VariableError[0].FullyQualifiedErrorId | Should -Be 'SNOWMultiRowInvalidValue,Set-SNOWRITMVariable'
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @("iphone") -ErrorVariable VariableError -ErrorAction SilentlyContinue
                $VariableError[0].FullyQualifiedErrorId | Should -Be 'SNOWMultiRowInvalidValue,Set-SNOWRITMVariable'
                Should -Invoke New-SNOWObject -Exactly 0
                Should -Invoke Remove-SNOWObject -Exactly 0
            }

            It "Should remove the rows it added and keep the existing rows if adding a row fails" {
                Mock -CommandName New-SNOWObject -MockWith {
                    [void]$Script:Calls.Add("new")
                    if($Script:Calls.Count -eq 3){ Write-Error "Insert failed" }else{ [PSCustomObject]@{ sys_id = "3{0:D31}" -f $Script:Calls.Count } }
                }
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @(@{ device_type = "a" }, @{ device_type = "b" }) -ErrorAction SilentlyContinue
                $Script:Calls | Should -Be @('new','new','new','remove 30000000000000000000000000000001','remove 30000000000000000000000000000002')
            }

            It "Should not change anything with -WhatIf" {
                Set-SNOWRITMVariable -sys_id $RitmID -Name "devices" -Value @(@{ device_type = "a" }) -WhatIf
                Should -Invoke Get-SNOWObject -Exactly 0 -ParameterFilter { $Table -eq 'sc_multi_row_question_answer' }
                Should -Invoke New-SNOWObject -Exactly 0
                Should -Invoke Remove-SNOWObject -Exactly 0
            }
        }
    }
}