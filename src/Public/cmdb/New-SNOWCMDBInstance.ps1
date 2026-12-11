function New-SNOWCMDBInstance {
    <#
    .SYNOPSIS
        Creates a CMDB configuration item using the CMDB Instance API
    .DESCRIPTION
        Creates a CI in the specified CMDB class through identification and reconciliation, optionally with inbound/outbound relations.
    .OUTPUTS
        PSCustomObject. The created CI with its attributes and relations (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWCMDBInstance
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest
    .EXAMPLE
        New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx01";ip_address="10.0.0.1"} -PassThru
        Creates a new linux server CI
    .EXAMPLE
        $Relation = @{target="<target ci sys_id>";type="<cmdb_rel_type sys_id>"}
        New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name="lnx02"} -OutboundRelations $Relation
        Creates a new linux server CI with an outbound relation
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The CMDB class, e.g cmdb_ci_linux_server
        $ClassName,
        [Parameter(Mandatory)]
        [hashtable]
        #CI field names and values
        $Attributes,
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
        #Returns the created CI
        $PassThru
    )
    Begin {
        $BaseURL = "api/now/cmdb/instance"
    }
    Process {
        $URI = "$BaseURL/$ClassName"
        $Body = @{
            attributes = $Attributes
            source     = $Source
        }
        if($InboundRelations){
            $Body.inbound_relations = $InboundRelations
        }
        if($OutboundRelations){
            $Body.outbound_relations = $OutboundRelations
        }
        $Body = $Body | ConvertTo-Json -Depth 10 -Compress

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
