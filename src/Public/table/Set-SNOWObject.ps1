function Set-SNOWObject {
    <#
    .SYNOPSIS
        Updates a new servicenow record
    .DESCRIPTION
        Updates a record in the specified table
    .OUTPUTS
        PSCustomObject. The full table record (requires -PassThru).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWObject
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Get-SNOWObject -table "sys_user" -query "user_name=bruce.wayne^active=true" | Set-SNOWObject -table "sys_user" -middle_name "Thomas"
        Updates the middle_name of the user record bruce.wayne in the sys_user table
    .EXAMPLE
        Set-SNOWObject -table "sys_user" -sys_id '02826bf03710200044e0bfc8bcbe5d3f' -properties @{middle_name="Thomas"}
        Updates the middle_name of the user record bruce.wayne in the sys_user table
    #> 
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias("sys_class_name")]
        [string]
        #The table name, e.g incident
        $Table,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({
            Confirm-SysID -Sys_ID $_ -ValidateScript
        })]
        [string]
        [alias('SysID')]
        #The sys_id of the record to update
        $Sys_ID,
        [Parameter()]
        [hashtable]
        #Field names and values to set. Keys must match the field names (not labels)
        $Properties,
        [Parameter()]
        [switch]
        #Sets field values using display values, required when setting encrypted fields (e.g user_password)
        $InputDisplayValue,
        [Parameter()]
        [switch]
        #Returns the updated record
        $PassThru,
        [Parameter(DontShow)]
        [switch]
        #Returns the request for Invoke-SNOWBatch instead of making the call
        $AsBatchRequest
     )

    Process {
        Invoke-SNOWTableUPDATE -table $Table -Parameters $PSBoundParameters
    }
}