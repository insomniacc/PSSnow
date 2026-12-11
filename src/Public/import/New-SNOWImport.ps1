function New-SNOWImport {
    <#
    .SYNOPSIS
        Sends new record/s to the import API
    .DESCRIPTION
        The import API can be used to push data into staging tables with transform maps.
        -Properties inserts a single record and runs the transform synchronously.
        -Records inserts multiple records in a single call (insertMultiple), transforms run asynchronously by default.
    .EXAMPLE
        $Movies = import-csv -Path "C:\temp\movies.csv"
        $Imports = ForEach($Movie in $Movies){
            $MovieProperties = @{
                u_title = $Movie."Movie Title"
                u_director = $Movie.Director
                u_actor = $Movie."Lead Actor"
                u_genre = $Movie.Genre
            }
            New-SNOWImport -table "u_moviesimport" -properties $MovieProperties
        }
        $Imports.result | Group-Object status | Select Count,Name
    .EXAMPLE
        $Records = Import-Csv -Path "C:\temp\movies.csv" | ForEach-Object {
            @{ "Title" = $_."Movie Title"; "Director" = $_.Director }
        }
        New-SNOWImport -Table "u_moviesimport" -Records $Records
        Inserts all records in a single call. Keys are column labels by default (configurable in sys_rest_insert_multiple).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWImport
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest
    #>

    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName='Single')]
    param(
        [Parameter(Mandatory)]
        [string]
        #The staging (import set) table name
        $Table,
        [Parameter(Mandatory, ValueFromPipeline, ParameterSetName='Single')]
        [ValidateCount(1, [int]::MaxValue)]
        [hashtable]
        #A single record as field name/value pairs
        $Properties,
        [Parameter(Mandatory, ParameterSetName='Multiple')]
        [ValidateCount(1, [int]::MaxValue)]
        [hashtable[]]
        #Multiple records to insert in one call (insertMultiple)
        $Records,
        [Parameter(ParameterSetName='Multiple')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #Adds the import to an existing Multi Import Set
        $MultiImportSetID,
        [Parameter(ParameterSetName='Multiple')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of an import set that must complete before this one runs (asynchronous transforms only)
        $RunAfter,
        [Parameter(DontShow)]
        #Returns the request for Invoke-SNOWBatch instead of making the call
        [switch]$AsBatchRequest
    )

    Begin {
        $BaseURL = "api/now/v1/import/"
    }

    Process {
        if($PSCmdlet.ParameterSetName -eq 'Multiple'){
            $URI  = ConvertTo-QueryString -BaseURL "$BaseURL$Table/insertMultiple" -QueryParameters @{
                multi_import_set_id = $MultiImportSetID
                run_after           = $RunAfter
            }
            $Body = @{ records = $Records } | ConvertTo-Json -Depth 10 -Compress
        }else{
            $URI  = $BaseURL + $Table
            $Body = Format-Hashtable -Hashtable $Properties -KeysToLowerCase
            $Body = $Body | ConvertTo-Json -Depth 10 -Compress
        }

        if($AsBatchRequest.IsPresent -or $script:SNOWBatchMode){
            return (ConvertTo-BatchRequest -URI $URI -Method 'POST' -Body $Body)
        }

        #? API Call
        if($PSCmdlet.ShouldProcess($URI,'POST')){
            Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
        }
    }
}
