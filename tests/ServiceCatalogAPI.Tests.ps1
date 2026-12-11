$ModulePath = Join-Path ($PSScriptRoot | Split-Path -parent) "src"
$ProjectName = "PSSnow"
Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

InModuleScope $ProjectName {
    BeforeAll {
        function New-SNOWGUID {
            (new-guid).guid -replace "-"
        }

        #Get mock data
        $CartItem = Import-Clixml -path "$PSScriptRoot\MockedResponses\Invoke-SNOWSCCart.xml"
        $CheckedOutCart = Import-Clixml -path "$PSScriptRoot\MockedResponses\Invoke-SNOWSCCart_CheckedOut.xml"
        $CartWithItem = Import-Clixml -path "$PSScriptRoot\MockedResponses\Get-SNOWSCCart_WithItem.xml"
        $CartEmpty = Import-Clixml -path "$PSScriptRoot\MockedResponses\Get-SNOWSCCart_Empty.xml"
        $Cart = $CartEmpty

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


        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/add_to_cart' -and 
            $METHOD -eq "POST" -and
            $UseRestMethod.IsPresent
        } -MockWith {
            $script:Cart = $CartWithItem
            $CartItem
        }

        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/checkout' -and 
            $METHOD -eq "POST" -and
            $UseRestMethod.IsPresent
        } -MockWith {
            $script:Cart = $CartEmpty
            $CheckedOutCart
        }

        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/empty' -and 
            $METHOD -like "Delete" -and
            $UseRestMethod.IsPresent
        } -MockWith {
            $script:Cart = $CartEmpty
        }

        Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { 
            $URI -like '*/cart' -and
            $METHOD -eq "GET" -and
            $UseRestMethod.IsPresent
        } -MockWith {
            $script:Cart
        }
    }

    Describe "Get-SNOWSCCart" {
        It "Should return the current user's cart" {
            $script:Cart = $CartWithItem
            $Output = Get-SNOWSCCart
            $Output | Should -Be $CartWithItem.result
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*api/sn_sc/servicecatalog/cart' -and $Method -eq "GET" }
        }
    }

    Describe "Get-SNOWSCCart items" {
        It "Should combine the items grouped by recurring frequency into an items property" {
            $script:Cart = [PSCustomObject]@{ result = [PSCustomObject]@{
                cart_id        = "d8653e5e83091310c0b374f6feaad3ce"
                subtotal_price = "`$2,099.99"
                none           = [PSCustomObject]@{ subtotal_price = "`$999.99"; items = @([PSCustomObject]@{ cart_item_id = "a1"; item_name = "Phone" }) }
                yearly         = [PSCustomObject]@{ subtotal_price = "`$1,100.00"; items = @([PSCustomObject]@{ cart_item_id = "b2"; item_name = "Laptop" }) }
            } }
            $Output = Get-SNOWSCCart
            $Output.items.cart_item_id | Should -Be @("a1","b2")
            $Output.yearly.items.cart_item_id | Should -Be "b2"
        }

        It "Should keep an existing items property" {
            $script:Cart = [PSCustomObject]@{ result = [PSCustomObject]@{ cart_id = "c1"; items = @([PSCustomObject]@{ cart_item_id = "x9" }) } }
            (Get-SNOWSCCart).items.cart_item_id | Should -Be "x9"
        }
    }

    Describe "New-SNOWSCCartItem" {
        BeforeEach {
            $script:Cart = $CartEmpty
        }

        It "Should add an item to the cart [w/o passthru]" {
            $ItemProperties = @{
                primary_contact  = New-SNOWGUID
                cost_center      = New-SNOWGUID
                ip_range         = "127.0.0.1"
                business_purpose = "testing"
            }
            $Output = New-SNOWSCCartItem -Sys_ID (New-SNOWGUID) -Properties $ItemProperties
            
            $script:Cart.result.none | Should -Not -BeNullOrEmpty
            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $URI -like '*/add_to_cart' -and 
                $METHOD -eq "POST"
            } -Exactly 1
        }

        It "Should add an item to the cart [passthru]" {
            $ItemProperties = @{
                primary_contact  = New-SNOWGUID
                cost_center      = New-SNOWGUID
                ip_range         = "127.0.0.1"
                business_purpose = "testing"
            }
            $Output = New-SNOWSCCartItem -Sys_ID (New-SNOWGUID) -Properties $ItemProperties -PassThru

            $script:Cart.result.none | Should -Not -BeNullOrEmpty
            $Output | Should -BeExactly $CartItem.result

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $URI -like '*/add_to_cart' -and 
                $METHOD -eq "POST"
            } -Exactly 1
        }
    }

    Describe "Invoke-SNOWSCCart" {
        BeforeEach {
            $script:Cart = $CartWithItem
        }

        It "Should -checkout and return the request" {
            $Output = Invoke-SNOWSCCart -CheckOut -PassThru
            $Output.request_number | Should -BeLike "REQ*"
            $script:Cart.result | Should -BeExactly $CartEmpty.result

            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
        }

        It "Should -empty the current cart" {
            $Output = Invoke-SNOWSCCart -Empty
            $Output | Should -BeNullOrEmpty
            $script:Cart.result | Should -BeExactly $CartEmpty.result

            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $URI -like '*/cart'
            } -Exactly 1
            Should -Invoke Invoke-SNOWWebRequest -ParameterFilter {
                $URI -like '*/empty' -and 
                $METHOD -eq "Delete"
            } -Exactly 1
        }

        It "Should -empty a specific cart" {
            $Output = Invoke-SNOWSCCart -Empty -sys_id (New-SNOWGUID)
            $Output | Should -BeNullOrEmpty
            $script:Cart.result | Should -BeExactly $CartEmpty.result

            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
        }

        It "Should -SubmitOrder and return the request" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/cart/submit_order' -and $METHOD -eq "POST" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ request_number = "REQ0010001"; request_id = (New-SNOWGUID) } }
            }
            $Output = Invoke-SNOWSCCart -SubmitOrder -PassThru
            $Output.request_number | Should -BeLike "REQ*"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1
        }
    }

    Describe "Service Catalog item and catalog lookups" {
        BeforeAll {
            $LookupResponse = [PSCustomObject]@{ result = @([PSCustomObject]@{ sys_id = (New-SNOWGUID); title = "Dummy" }) }
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $METHOD -eq "GET" -and $UseRestMethod.IsPresent } -MockWith { $LookupResponse }
        }

        It "Get-SNOWSCCatalog should list catalogs with search text" {
            $Output = Get-SNOWSCCatalog -Text "Service Catalog" -Limit 5
            $Output | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like '*/servicecatalog/catalogs?*sysparm_text=Service%20Catalog*' -and $URI -like '*sysparm_limit=5*' }
        }

        It "Get-SNOWSCCatalog should get a specific catalog" {
            $SysID = New-SNOWGUID
            $Output = Get-SNOWSCCatalog -Sys_ID $SysID
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*/servicecatalog/catalogs/$SysID" }
        }

        It "Get-SNOWSCCategory should list the top level categories of a piped catalog" {
            $SysID = New-SNOWGUID
            $Output = [PSCustomObject]@{ sys_id = $SysID } | Get-SNOWSCCategory -TopLevelOnly
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*/servicecatalog/catalogs/$SysID/categories?sysparm_top_level_only=true" }
        }

        It "Get-SNOWSCCategory should get a specific category" {
            $SysID = New-SNOWGUID
            $Output = Get-SNOWSCCategory -Category $SysID
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*/servicecatalog/categories/$SysID" }
        }

        It "Get-SNOWSCCatalogItem should filter items" {
            $Catalog = New-SNOWGUID
            $Output = Get-SNOWSCCatalogItem -Text "laptop" -Catalog $Catalog -Offset 10 -Limit 5
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like '*/servicecatalog/items?*' -and
                $URI -like '*sysparm_text=laptop*' -and
                $URI -like "*sysparm_catalog=$Catalog*" -and
                $URI -like '*sysparm_offset=10*' -and
                $URI -like '*sysparm_limit=5*'
            }
        }

        It "Get-SNOWSCCatalogItem should get a specific item from the pipeline" {
            $SysID = New-SNOWGUID
            $Output = [PSCustomObject]@{ sys_id = $SysID } | Get-SNOWSCCatalogItem
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*/servicecatalog/items/$SysID" }
        }
    }

    Describe "New-SNOWSCOrder" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/order_now' -and $METHOD -eq "POST" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ request_number = "REQ0010002"; table = "sc_request" } }
            }
        }

        It "Should order an item and return the request [passthru]" {
            $RequestedFor = New-SNOWGUID
            $Output = New-SNOWSCOrder -Sys_ID (New-SNOWGUID) -Properties @{business_purpose="testing"} -Quantity 2 -RequestedFor $RequestedFor -PassThru
            $Output.request_number | Should -Be "REQ0010002"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $Json.sysparm_quantity -eq 2 -and
                $Json.sysparm_requested_for -eq $RequestedFor -and
                $Json.variables.business_purpose -eq "testing"
            }
        }

        It "Should not return output without -PassThru" {
            New-SNOWSCOrder -Sys_ID (New-SNOWGUID) | Should -BeNullOrEmpty
        }
    }

    Describe "Service Catalog request encoding" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $METHOD -in "POST","PUT" } -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{} } }
        }

        #Non ASCII values are built from char codes so the test file itself stays ASCII (5.1 reads BOM-less files as ANSI)
        It "<Command> should send JSON as UTF-8" -ForEach @(
            @{ Command = "New-SNOWSCCartItem"; Splat = @{ Sys_ID = "04b7e94b4f7b4200086eeed18110c7fd"; Properties = @{ name = "Zo$([char]0xEB) M$([char]0xFC)ller" } } }
            @{ Command = "New-SNOWSCOrder"; Splat = @{ Sys_ID = "04b7e94b4f7b4200086eeed18110c7fd"; Properties = @{ name = "Zo$([char]0xEB) M$([char]0xFC)ller" } } }
            @{ Command = "Set-SNOWSCCartItem"; Splat = @{ Cart_Item_ID = "04b7e94b4f7b4200086eeed18110c7fd"; Quantity = 1; Properties = @{ name = "Zo$([char]0xEB) M$([char]0xFC)ller" } } }
            @{ Command = "Invoke-SNOWSCRecordProducer"; Splat = @{ Sys_ID = "04b7e94b4f7b4200086eeed18110c7fd"; Properties = @{ name = "Zo$([char]0xEB) M$([char]0xFC)ller" } } }
        ) {
            & $Command @Splat
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $ContentType -eq 'application/json;charset=utf-8' -and ($Body | ConvertFrom-Json).variables.name -eq "Zo$([char]0xEB) M$([char]0xFC)ller"
            }
        }

        It "Should reject a quantity of 0" {
            { New-SNOWSCCartItem -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -Quantity 0 } | Should -Throw
        }
    }

    Describe "Invoke-SNOWSCRecordProducer" {
        It "Should submit a record producer" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/submit_producer' -and $METHOD -eq "POST" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ number = "INC0010001"; table = "incident" } }
            }
            $Output = Invoke-SNOWSCRecordProducer -Sys_ID (New-SNOWGUID) -Properties @{urgency="2"} -PassThru
            $Output.number | Should -Be "INC0010001"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { ($Body | ConvertFrom-Json).variables.urgency -eq "2" }
        }
    }

    Describe "Set-SNOWSCCartItem / Remove-SNOWSCCartItem" {
        BeforeAll {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/servicecatalog/cart/*' -and $METHOD -in "PUT","DELETE" -and $UseRestMethod.IsPresent } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ cart_id = "dummy" } }
            }
        }

        It "Should update a piped cart item" {
            $CartItemID = New-SNOWGUID
            $Output = [PSCustomObject]@{ cart_item_id = $CartItemID; quantity = 1 } | Set-SNOWSCCartItem -Quantity 3 -PassThru
            $Output.cart_id | Should -Be "dummy"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -like "*/servicecatalog/cart/$CartItemID" -and $METHOD -eq "PUT" -and ($Body | ConvertFrom-Json).sysparm_quantity -eq 3
            }
        }

        It "Should remove a piped cart item" {
            $CartItemID = New-SNOWGUID
            $Output = [PSCustomObject]@{ cart_item_id = $CartItemID } | Remove-SNOWSCCartItem
            $Output | Should -BeNullOrEmpty
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -like "*/servicecatalog/cart/$CartItemID" -and $METHOD -eq "DELETE" }
        }
    }

    Describe "Service Catalog wishlist, order guides, delegation and delivery address" {
        BeforeAll {
            $ItemID = "04b7e94b4f7b4200086eeed18110c7fd"
            Mock -CommandName Invoke-SNOWWebRequest -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ ok = $true } } }
        }

        It "Should get the wishlist and a wishlist item" {
            Get-SNOWSCWishlist | Out-Null
            [PSCustomObject]@{ cart_item_id = $ItemID } | Get-SNOWSCWishlist | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_sc/servicecatalog/wishlist" -and $Method -eq "GET" }
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_sc/servicecatalog/wishlist/$ItemID" }
        }

        It "Should add an item to the wishlist" {
            New-SNOWSCWishlistItem -Sys_ID $ItemID -Properties @{ business_purpose = "Spare" } -Quantity 2
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $Json = $Body | ConvertFrom-Json
                $URI -eq "api/sn_sc/servicecatalog/items/$ItemID/add_to_wishlist" -and $Method -eq "POST" -and $Json.sysparm_quantity -eq 2 -and $Json.variables.business_purpose -eq "Spare"
            }
        }

        It "Should get the items selected by an order guide" {
            Get-SNOWSCOrderGuideItem -Sys_ID $ItemID -Properties @{ position = "developer" } | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_sc/servicecatalog/items/$ItemID/submit_guide" -and $Method -eq "PUT" -and ($Body | ConvertFrom-Json).variables.position -eq "developer"
            }
        }

        It "Should check out an order guide" {
            $Items = @( @{ sys_id = "e0d08b13c3330100c8b837659bba8fb4"; sysparm_quantity = 1; variables = @{} } )
            $Output = Invoke-SNOWSCOrderGuide -Sys_ID $ItemID -Items $Items -PassThru
            $Output.ok | Should -BeTrue
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_sc/servicecatalog/items/$ItemID/checkout_guide" -and $Method -eq "POST" -and ($Body | ConvertFrom-Json).items[0].sys_id -eq "e0d08b13c3330100c8b837659bba8fb4"
            }
        }

        It "Should combine the grouped cart items returned by an order guide checkout" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like "*checkout_guide" } -MockWith {
                [PSCustomObject]@{ result = [PSCustomObject]@{ cart_id = "c1"; none = [PSCustomObject]@{ items = @([PSCustomObject]@{ item_name = "Corp VPN" }) }; yearly = [PSCustomObject]@{ items = @([PSCustomObject]@{ item_name = "Laptop" }) } } }
            }
            $Output = Invoke-SNOWSCOrderGuide -Sys_ID $ItemID -Items @( @{ sys_id = "e0d08b13c3330100c8b837659bba8fb4" } ) -PassThru
            $Output.items.item_name | Should -Be @("Corp VPN", "Laptop")
        }

        It "Should check for invalid delegated users" {
            Get-SNOWSCInvalidDelegatedUser -Sys_ID $ItemID -User "02826bf03710200044e0bfc8bcbe5d3f","574ed78647e92110d3e5fa8bd36d437e" | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_sc/servicecatalog/items/$ItemID/get_invalid_delegated_users" -and ($Body | ConvertFrom-Json).sysparm_also_request_for -eq "02826bf03710200044e0bfc8bcbe5d3f,574ed78647e92110d3e5fa8bd36d437e"
            }
        }

        It "Should get the delivery address for a piped user" {
            [PSCustomObject]@{ sys_id = "02826bf03710200044e0bfc8bcbe5d3f" } | Get-SNOWSCDeliveryAddress | Out-Null
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_sc/servicecatalog/cart/delivery_address/02826bf03710200044e0bfc8bcbe5d3f" -and $Method -eq "GET" }
        }
    }

    Describe "Test-SNOWSCItemDelegation / Get-SNOWSCVariableDisplayValue" {
        BeforeAll {
            $ItemID = "04b7e94b4f7b4200086eeed18110c7fd"
            $UserID = "62826bf03710200044e0bfc8bcbe5df1"
        }

        It "Should return true when the user has acquisition rights (nested result)" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/delegation/*' } -MockWith { [PSCustomObject]@{ result = [PSCustomObject]@{ result = $true } } }
            Test-SNOWSCItemDelegation -Sys_ID $ItemID -User $UserID | Should -BeTrue
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter { $URI -eq "api/sn_sc/servicecatalog/items/$ItemID/delegation/$UserID" -and $Method -eq "GET" }
        }

        It "Should return false when the user has no acquisition rights (flat result)" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/delegation/*' } -MockWith { [PSCustomObject]@{ result = $false } }
            $Output = [PSCustomObject]@{ sys_id = $ItemID } | Test-SNOWSCItemDelegation -User $UserID
            $Output | Should -BeOfType [bool]
            $Output | Should -BeFalse
        }

        It "Should return the display value of a variable" {
            Mock -CommandName Invoke-SNOWWebRequest -ParameterFilter { $URI -like '*/display_value' } -MockWith { [PSCustomObject]@{ result = "Abel Tuter (Architect)" } }
            Get-SNOWSCVariableDisplayValue -Sys_ID "2a3947a10a0a020e007f12648f8790c0" -Value $UserID | Should -Be "Abel Tuter (Architect)"
            Should -Invoke Invoke-SNOWWebRequest -Exactly 1 -ParameterFilter {
                $URI -eq "api/sn_sc/servicecatalog/variables/2a3947a10a0a020e007f12648f8790c0/display_value" -and $Method -eq "POST" -and
                $ContentType -eq "application/json;charset=utf-8" -and ($Body | ConvertFrom-Json).sysparm_value -eq $UserID
            }
        }
    }
}
