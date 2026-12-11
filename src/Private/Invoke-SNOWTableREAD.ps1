function Invoke-SNOWTableREAD {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [hashtable]
        $Parameters,
        [Parameter(Mandatory)]
        [string]
        $Table,
        [Parameter()]
        [int]
        #Default pagination value (set with Set-SNOWPagination)
        $PaginationAmount = $Script:SNOWPaginationDefault
    )

    BEGIN {
        #? A pagination amount of 0 would never advance the offset, fall back to the module default
        if($PaginationAmount -le 0){
            $PaginationAmount = 1000
        }
        $EnablePagination = $True
        $BaseURL = "api/now/v2/table/$Table"
        $DefaultParameterList = Import-DefaultParamSet -TemplateFunction "Get-SNOWObject" -AsStringArray -IncludeCommon
        $Parameters = Format-Hashtable -Hashtable $Parameters -KeysToLowerCase
        #Empty values are ignored, but $false is kept as a valid filter (e.g -active $false)
        $QueryParameters = @($Parameters.GetEnumerator() | Where-Object {$_.Key -notin $DefaultParameterList -and "$($_.Value)" -ne ''})

        $Results = [System.Collections.ArrayList]@()
    }

    PROCESS {
        #? Single record lookups and user defined offsets/limits within the page size do not need pagination
        #Record numbers (RITM, INC, SCTASK etc.) are unique, so there is nothing to paginate unless a limit was explicitly requested
        if($Parameters.ContainsKey('sys_id') -or $Parameters.ContainsKey('offset') -or ($Parameters.ContainsKey('number') -and -not $Parameters.ContainsKey('limit'))){
            $EnablePagination = $False
        }
        if($Parameters.ContainsKey('limit') -and $Parameters.limit -le $PaginationAmount){
            $EnablePagination = $False
            $PaginationAmount = $Parameters.limit
        }

        #? Lookup type
        if($Parameters.ContainsKey('sys_id')){
            #Direct Record, only ever a single result
            $URI = "$BaseURL/$($Parameters.sys_id)"
        }else{
            #Parameters supplied on the inherited function (e.g -number, -state) are sent as name-value pairs, which accept display values (e.g -state Closed)
            $URI = ConvertTo-QueryString -BaseURL $BaseURL -QueryParameters $QueryParameters

            #String queries that can be copied directly from SNOW, ServiceNow applies them together with any name-value pairs
            $QueryString = @($Parameters.query | Where-Object {$_})

            #Results are ordered while paginating, without an order records can be repeated or skipped between pages
            if($EnablePagination -and ($QueryString -join '^') -notmatch 'ORDERBY'){
                $QueryString += 'ORDERBYsys_id'
            }
            if($QueryString){
                $Separator = if($URI.Contains('?')){ '&' }else{ '?' }
                $URI = "$URI$($Separator)sysparm_query=$([System.Uri]::EscapeDataString($QueryString -join '^'))"
            }
        }

        #? Additional query modifiers
        $Modifiers = @(Switch ($Parameters.Keys){
            "fields"                { "sysparm_fields=$($Parameters.fields.ToLower() -join ',')" }
            "displayvalue"          { "sysparm_display_value=$($Parameters.displayvalue)" }
            "excludereferencelinks" { "sysparm_exclude_reference_link=$($Parameters.excludereferencelinks.ToString().ToLower())" }
            "restrictdomain"        { "sysparm_query_no_domain=$($Parameters.restrictdomain.ToString().ToLower())" }
            "sysparmview"           { "sysparm_view=$($Parameters.sysparmview.ToString().ToLower())" }
            "offset"                { "sysparm_offset=$($Parameters.offset)" }
        })

        #? Always apply the limit (Default pagination or user defined)
        $Modifiers += "sysparm_limit=$PaginationAmount"
        $Separator = if($URI.Contains('?')){ '&' }else{ '?' }
        $URI = "$URI$Separator$($Modifiers -join '&')"

        #Not included properties:
        # sysparm_no_count - X-Total-Count is used to safely bound pagination
        # sysparm_query_category - not sure what the use case would be for this, haven't included it
        # sysparm_suppress_pagination_header - the Link header is required for pagination

        #? API Call, failures are written by Invoke-SNOWWebRequest (not caught and re-written, which would duplicate them in -ErrorVariable)
        if($EnablePagination){
            $Offset = 0
            Do{
                Write-Verbose "$URI&sysparm_offset=$Offset"
                $Response = Invoke-SNOWWebRequest -URI "$URI&sysparm_offset=$Offset" -Method GET -ErrorVariable WebError
                if($WebError){ return }
                $Page = @(($Response.Content | ConvertFrom-Json).Result)
                if($Page.Count -gt 0){
                    $Results.AddRange($Page)
                }
                $Offset += $PaginationAmount

                <#
                    Continue only while all of the following are true:
                    - SNOW returned a 'next' link
                    - The offset is still within X-Total-Count (guards against a 'next' link being returned indefinitely)
                    - The user defined limit (if any) has not been reached
                    Page size is not used as an exit condition, SNOW applies ACLs after the limit so partial or empty pages can occur mid result set.
                #>
                $TotalCount = 0
                [void][int]::TryParse("$($Response.Headers.'X-Total-Count')", [ref]$TotalCount)
                $MorePages = "$($Response.Headers.Link)" -like '*rel="next"*' -and
                             ($TotalCount -eq 0 -or $Offset -lt $TotalCount) -and
                             (-not $Parameters.ContainsKey('limit') -or $Results.Count -lt $Parameters.limit)
            }While($MorePages)

            if($Parameters.ContainsKey('limit')){
                #? Array slice rather than Select-Object -First, which adds a StopUpstreamCommandsException to -ErrorVariable on PS 5.1
                if($Results.Count -gt $Parameters.limit){
                    $Results = @($Results[0..($Parameters.limit - 1)])
                }
            }
        }else{
            Write-Verbose $URI
            $Results = (Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method GET -ErrorVariable WebError).Result
            #? A failed lookup returns nothing rather than $null
            if($WebError){ return }
        }

        Return $Results
    }
}
