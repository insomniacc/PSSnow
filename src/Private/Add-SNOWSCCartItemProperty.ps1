function Add-SNOWSCCartItemProperty {
    #? Cart responses group items by recurring frequency (e.g none, monthly, yearly), each group has its own items property.
    #? Combines them into a top level items property, so (Get-SNOWSCCart).items returns every item in the cart.
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Cart
    )
    Process {
        if($Cart -and -not $Cart.PSObject.Properties['items']){
            $Items = @(
                foreach($Group in $Cart.PSObject.Properties){
                    if($Group.Value -is [PSCustomObject] -and $Group.Value.PSObject.Properties['items']){
                        $Group.Value.items
                    }
                }
            )
            $Cart | Add-Member -NotePropertyName 'items' -NotePropertyValue $Items
        }
        return $Cart
    }
}
