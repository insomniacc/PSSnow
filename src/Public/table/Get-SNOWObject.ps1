function Get-SNOWObject {
    <#
    .SYNOPSIS
        Retrieves a servicenow table API object
    .DESCRIPTION
        A template function for getting records from the table API
    .NOTES
        Queries can be copied directly from SNOW by right clicking on the end of the query string, this can be used within the query parameter.
    .INPUTS
        String. Any servicenow object with a sys_id property.
    .OUTPUTS
        PSCustomObject. The full table record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWObject
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Get-SNOWObject -table 'sys_user' -limit 1 -verbose
        Returns a single user from the sys_user table
    .EXAMPLE
        Get-SNOWObject -table 'sc_request' -query 'active=true' -limit 1
        Returns a single user from the sys_user table
    #>    

    [CmdletBinding()]
    param (
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias("sys_class_name")]
        [string]
        #The table name, e.g incident
        $Table,
        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        [alias('SysID')]
        #The sys_id of a record to return directly
        $Sys_ID,
        [Parameter()]
        [string]
        #Can be copied directly from the snow web gui
        $Query,
        [Parameter()]
        [ValidateCount(1,1000)]
        [array]
        #Which fields should be returned
        $Fields,
        [Parameter()]
        [ValidateSet("true","false","all")]
        [string]
        #The query returns either the display value, the actual value in the database, or both.
        $DisplayValue,
        [Parameter()]
        [switch]
        #Removes http links from reference fields
        $ExcludeReferenceLinks,
        [Parameter()]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of records to skip, disables automatic pagination
        $Offset,
        [Parameter()]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Maximum number of records to return
        $Limit,
        [Parameter()]
        [switch]
        #Includes records from domains the logged in user is not configured to access (sysparm_query_no_domain). Only available to system administrators or the query_no_domain_table_api role.
        $RestrictDomain = $false,
        [Parameter(DontShow)]
        [ValidateSet("desktop","mobile","both")]
        [string]
        #UI view for which to render the data. Determines the fields returned in the response.
        $SysParmView
    )

    Process {
        Invoke-SNOWTableREAD -table $Table -Parameters $PSBoundParameters
    }
}