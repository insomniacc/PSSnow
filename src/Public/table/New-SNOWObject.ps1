function New-SNOWObject {
    <#
    .SYNOPSIS
        Creates a new servicenow table record
    .DESCRIPTION
        Creates a record in the specified table
    .OUTPUTS
        PSCustomObject. The full table record (requires -PassThru).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWObject
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        $Properties = @{
            user_name = "bruce.wayne"
            title = "Director"
            first_name = "Bruce"
            last_name = "Wayne"
            department = "Finance"
            email = "Bruce@WayneIndustries.com"
        }
        New-SNOWObject -Table 'sys_user' -Properties $Properties -PassThru
        Creates a new user called bruce wayne in the sys_user table
    #> 
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The table name, e.g incident
        $Table,
        [Parameter()]
        [hashtable]
        # Keys must exactly match the names in the snow table. Not the display values in the web front end. Case sensitive.
        $Properties,
        [Parameter()]
        [switch]
        # This flag is required when setting encrypted fields (e.g user_password)
        $InputDisplayValue,
        [Parameter()]
        [switch]
        #Returns the created record
        $PassThru,
        [Parameter(DontShow)]
        [switch]
        #Returns the request for Invoke-SNOWBatch instead of making the call
        $AsBatchRequest
     )

    Process {
        Invoke-SNOWTableCREATE -table $Table -Parameters $PSBoundParameters
    }
}