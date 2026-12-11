function Remove-SNOWObject {
    <#
    .SYNOPSIS
        Removes a new servicenow record in the specified table
    .DESCRIPTION
        Removes a new servicenow record in the specified table
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWObject
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Remove-SNOWObject -table "sys_user" -sys_id "02826bf03710200044e0bfc8bcbe5d3f" -confirm:$false
        Removes the specified user with the matching sys_id from the sys_user table and bypasses confirmation
    .EXAMPLE
        Get-SNOWUser -user_name 'bruce.wayne9' -limit 1 | Remove-SNOWObject -table 'sys_user'
        Removes the specified user with the matching sys_id from the sys_user table, after prompt confirmation
    #> 
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param (      
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the record to remove
        $Sys_ID,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias("sys_class_name")]
        [string]
        #The table name, e.g incident
        $Table,
        [Parameter()]
        [switch]
        #Includes records from domains the logged in user is not configured to access (sysparm_query_no_domain)
        $RestrictDomain = $false,
        [Parameter(DontShow)]
        [switch]
        #Returns the request for Invoke-SNOWBatch instead of making the call
        $AsBatchRequest
    )

    Process {
        Invoke-SNOWTableDELETE -table $Table -Parameters $PSBoundParameters
    }
}