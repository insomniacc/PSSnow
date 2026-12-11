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

    Describe "Get-SNOWUserRoleInheritance" {
        It "Should get the role inheritance of a piped user" {
            Mock -CommandName Invoke-SNOWWebRequest -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ user_name = "Abel Tuter"; from_role = @("itil"); from_group = @("Service Desk > itil") } }
            }
            $Output = [PSCustomObject]@{ sys_id = "62826bf03710200044e0bfc8bcbe5df1"; user_name = "abel.tuter" } | Get-SNOWUserRoleInheritance
            $Output.user_name | Should -Be "Abel Tuter"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/global/user_role_inheritance?user_sysid=62826bf03710200044e0bfc8bcbe5df1" -and $Method -eq "GET" }
        }

        It "Should validate the sys_id" {
            { Get-SNOWUserRoleInheritance -Sys_ID "not-a-sys-id" } | Should -Throw
        }
    }
}
