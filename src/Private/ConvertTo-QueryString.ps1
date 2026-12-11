function ConvertTo-QueryString {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [String]
        $BaseURL,
        [Parameter()]
        #A hashtable (or ordered dictionary) or an array of DictionaryEntry objects
        $QueryParameters
    )

    $Properties = if($QueryParameters -is [System.Collections.IDictionary]){ $QueryParameters.GetEnumerator() }else{ $QueryParameters }

    #? Values are percent encoded as UTF-8, empty values are skipped but $false is kept as a valid filter value (e.g -active $false)
    $QueryString = @(foreach($Property in $Properties){
        if("$($Property.Value)" -ne ''){
            $Value = if($Property.Value -is [bool]){ $Property.Value.ToString().ToLower() }else{ "$($Property.Value)" }
            "$([System.Uri]::EscapeDataString($Property.Key))=$([System.Uri]::EscapeDataString($Value))"
        }
    }) -join '&'

    if(-not $QueryString){
        return $BaseURL
    }
    Return "$BaseURL`?$QueryString"
}
