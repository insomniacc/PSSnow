function Set-SNOWCMDBInstance {
    <#
    .SYNOPSIS
        Updates a CMDB configuration item using the CMDB Instance API
    .DESCRIPTION
        Updates the attributes of a CI through identification and reconciliation. Relations are not changed, see New-SNOWCMDBRelation and Remove-SNOWCMDBRelation.
        By default only the attributes provided are updated (PATCH), -Replace uses a full update (PUT).
    .OUTPUTS
        PSCustomObject. The updated CI with its attributes and relations (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWCMDBInstance
    .LINK
        https://docs.servicenow.com/csh?topicname=cmdb-instance-api.html&version=latest
    .EXAMPLE
        Set-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "3a70f789c0a8ce010091b0ea635b982a" -Source "ServiceNow" -Attributes @{ram="16384"}
        Updates the ram attribute of the specified CI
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
        [hashtable]
        #CI field names and values to update
        $Attributes,
        [Parameter(Mandatory)]
        [string]
        #Discovery source, must be a valid choice for the discovery_source field (e.g ServiceNow)
        $Source,
        [Parameter()]
        [switch]
        #Uses a full update (PUT) rather than a partial update (PATCH)
        $Replace,
        [Parameter()]
        [switch]
        #Returns the updated CI
        $PassThru
    )
    Begin {
        $BaseURL = "api/now/cmdb/instance"
    }
    Process {
        $URI = "$BaseURL/$ClassName/$Sys_ID"
        $Body = @{
            attributes = $Attributes
            source     = $Source
        } | ConvertTo-Json -Depth 10 -Compress

        $Method = if($Replace.IsPresent){ 'PUT' }else{ 'PATCH' }
        if($PSCmdlet.ShouldProcess($URI,$Method)){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method $Method -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
