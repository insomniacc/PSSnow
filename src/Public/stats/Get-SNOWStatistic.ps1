  function Get-SNOWStatistic {
    <#
    .SYNOPSIS
        Used to interact with the aggregate API to get statistics on table data
    .DESCRIPTION
        Retrieves records for the specified table and performs aggregate functions to return statistics.
    .NOTES
        For Aggregate API requests, you must have read access for all records in the table you query. If an ACL prevents the requesting user from accessing any record in the table, the request returns a 403 Forbidden error.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWStatistic
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AggregateAPI.html&version=latest
    .EXAMPLE
        Get-SNOWStatistic -Table "sys_user" -Query "active=true" -Count
        Returns the count of active users in the user table
    #>
    
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        #The table name, e.g incident
        $Table,
        [Parameter()]
        [array]
        # List of fields on which to perform each aggregate operation.
        $Fields,
        [Parameter()]
        [ValidateSet('avg','max','min','sum')]
        [string]
        #The aggregation function to perform on the fields parameter
        $FieldAggregation,
        [Parameter()]
        [ValidateSet('true','false','all')]
        [string]
        #The query returns either the display value, the actual value in the database, or both.
        $DisplayValue,
        [Parameter()]
        [array]
        #Fields by which to group the returned data
        $GroupBy,
        [Parameter()]
        [string]
        #You can specify an order using, fields or an aggregate including COUNT. E.g, 'AVG^state'. Ascending by default. Use ^DESC to sort in descending order, E.g 'state^DESC'
        $OrderBy,
        [Parameter()]
        #A ServiceNow encoded query, can be copied directly from the web ui
        $Query,
        [Parameter()]
        [string]
        #Additional query to filter based on an aggregate operation. e.g 'count^priority^>^3' to obtain the number of records within the query results with a priority greater than 3. You can specify multiple queries by separating each with a comma.
        $HavingQuery,
        [Parameter()]
        [switch]
        #Flag that determines whether to return the number of records returned by the query.
        $Count
    )
    
    process {
        if($Fields -and -not $FieldAggregation){
            Throw "-FieldAggregation must be specified when using -Fields"
        }

        $QueryParameters = [ordered]@{
            sysparm_query         = $Query
            sysparm_display_value = $DisplayValue
            sysparm_group_by      = $GroupBy -join ','
            sysparm_orderby       = $OrderBy
            sysparm_having        = $HavingQuery
            sysparm_count         = $(if($Count.IsPresent){ 'true' })
        }
        if($Fields){
            $QueryParameters["sysparm_$($FieldAggregation)_fields"] = $Fields -join ','
        }
        $URI = ConvertTo-QueryString -BaseURL "api/now/v1/stats/$Table" -QueryParameters $QueryParameters

        $Response = Invoke-SNOWWebRequest -UseRestMethod -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
