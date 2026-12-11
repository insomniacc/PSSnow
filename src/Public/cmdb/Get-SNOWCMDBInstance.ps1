function Get-SNOWCMDBInstance {
    <#
    .SYNOPSIS
        Retrieves CMDB configuration items using the CMDB Instance API
    .DESCRIPTION
        Returns a list of CIs (sys_id and name) for a CMDB class, or a single CI including its attributes and inbound/outbound relations.
        Get-SNOWCMDBCI can be used to query the cmdb_ci table directly.
    .OUTPUTS
        PSCustomObject. The CI record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWCMDBInstance
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest
    .EXAMPLE
        Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Query "nameSTARTSWITHlnx" -Limit 10
        Returns up to 10 linux servers with names starting 'lnx'
    .EXAMPLE
        Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a"
        Returns the attributes and relations for a specific CI
    #>
    [CmdletBinding(DefaultParameterSetName='List')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias('sys_class_name')]
        [string]
        #The CMDB class, e.g cmdb_ci_linux_server
        $ClassName,
        [Parameter(Mandatory, ParameterSetName='Instance', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the CI, returns its attributes and relations
        $Sys_ID,
        [Parameter(ParameterSetName='List')]
        [string]
        #An encoded query, can be copied directly from the snow web gui
        $Query,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of records to return
        $Limit,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of records to skip
        $Offset
    )
    Begin {
        $BaseURL = "api/now/cmdb/instance"
    }
    Process {
        if($PSCmdlet.ParameterSetName -eq 'Instance'){
            $URI = "$BaseURL/$ClassName/$Sys_ID"
        }else{
            $URI = ConvertTo-QueryString -BaseURL "$BaseURL/$ClassName" -QueryParameters @{
                sysparm_query  = $Query
                sysparm_limit  = $(if($Limit){ $Limit })
                sysparm_offset = $(if($Offset){ $Offset })
            }
        }

        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
