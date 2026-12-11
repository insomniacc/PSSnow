function Get-SNOWCMDBMeta {
    <#
    .SYNOPSIS
        Retrieves the metadata for a CMDB class
    .DESCRIPTION
        Returns the metadata for a CMDB class using the CMDB Meta API, including its attributes, parent class, identification rules and relationship rules.
    .OUTPUTS
        PSCustomObject. The class metadata.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBMeta
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-meta-api.html&version=latest
    .EXAMPLE
        (Get-SNOWCMDBMeta -ClassName "cmdb_ci_linux_server").attributes | Select-Object element, label, type
        Lists the attributes of the linux server class, e.g to build payloads for New-SNOWCMDBInstance
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias('sys_class_name')]
        [string]
        #The CMDB class, e.g cmdb_ci_linux_server
        $ClassName
    )
    Process {
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/now/cmdb/meta/$ClassName"
        if($Response){
            return $Response.result
        }
    }
}
