function ConvertFrom-SNOWDisplayValue {
    <#
    .SYNOPSIS
        Flattens records where each field is an object with value and display_value (e.g Change Management API responses)
    .DESCRIPTION
        'false' returns the values, 'true' the display values and 'all' leaves the record unchanged, matching sysparm_display_value in the Table API.
    #>
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $InputObject,
        [Parameter()]
        [ValidateSet('true','false','all')]
        [string]
        $DisplayValue = 'false'
    )
    Process {
        if($null -eq $InputObject -or $DisplayValue -eq 'all' -or $InputObject -isnot [PSCustomObject]){
            return $InputObject
        }
        $Record = [ordered]@{}
        foreach($Property in $InputObject.PSObject.Properties){
            $IsValuePair = $Property.Value -is [PSCustomObject] -and $Property.Value.PSObject.Properties.Name -contains 'display_value'
            $Record[$Property.Name] = if(-not $IsValuePair){
                $Property.Value
            }elseif($DisplayValue -eq 'true'){
                $Property.Value.display_value
            }else{
                $Property.Value.value
            }
        }
        [PSCustomObject]$Record
    }
}
