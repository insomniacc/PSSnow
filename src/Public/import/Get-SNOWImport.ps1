function Get-SNOWImport {
    <#
    .SYNOPSIS
        Retrieves an import set staging record and its transform result
    .DESCRIPTION
        Gets a record from an import set staging table along with the transformation result (target record, status and transform map)
    .NOTES
        Import set tables are cleaned up on a schedule, older records may no longer be available.
    .OUTPUTS
        PSCustomObject. The import set, staging table and transform result/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWImport
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ImportSetAPI.html&version=latest
    .EXAMPLE
        Get-SNOWImport -Table "u_moviesimport" -Sys_ID "c5d0e5a0db1310105d4e6a4a4b961921"
        Returns the transform result for a staging record
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]
        #The staging (import set) table name
        $Table,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the staging record
        $Sys_ID
    )
    Begin {
        $BaseURL = "api/now/v1/import/$Table"
    }
    Process {
        Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "$BaseURL/$Sys_ID"
    }
}
