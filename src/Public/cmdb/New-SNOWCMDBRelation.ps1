function New-SNOWCMDBRelation {
    <#
    .SYNOPSIS
        Adds relations to a CMDB configuration item
    .DESCRIPTION
        Adds inbound and/or outbound relations to an existing CI using the CMDB Instance API
    .OUTPUTS
        PSCustomObject. The CI with its attributes and relations (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBRelation
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest
    .EXAMPLE
        $Relation = @{target="<target ci sys_id>";type="<cmdb_rel_type sys_id>"}
        New-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -OutboundRelations $Relation
        Adds an outbound relation to the specified CI
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [alias('sys_class_name')]
        [string]
        #The CMDB class, e.g cmdb_ci_linux_server
        $ClassName,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the CI
        $Sys_ID,
        [Parameter(Mandatory)]
        [string]
        #Discovery source, must be a valid choice for the discovery_source field (e.g ServiceNow)
        $Source,
        [Parameter()]
        [hashtable[]]
        #Relations to create, each with a 'target' (CI sys_id) and 'type' (cmdb_rel_type sys_id)
        $InboundRelations,
        [Parameter()]
        [hashtable[]]
        #Relations to create, each with a 'target' (CI sys_id) and 'type' (cmdb_rel_type sys_id)
        $OutboundRelations,
        [Parameter()]
        [switch]
        #Returns the CI with its relations
        $PassThru
    )
    Begin {
        $BaseURL = "api/now/cmdb/instance"
        if(-not ($InboundRelations -or $OutboundRelations)){
            Throw "At least one of -InboundRelations or -OutboundRelations must be specified"
        }
    }
    Process {
        $URI = "$BaseURL/$ClassName/$Sys_ID/relation"
        $Body = @{
            source             = $Source
            inbound_relations  = @($InboundRelations | Where-Object {$_})
            outbound_relations = @($OutboundRelations | Where-Object {$_})
        } | ConvertTo-Json -Depth 10 -Compress

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
