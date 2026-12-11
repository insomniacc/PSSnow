function Get-SNOWSCInvalidDelegatedUser {
    <#
    .SYNOPSIS
        Checks which users a catalog item cannot be requested for
    .DESCRIPTION
        Returns the users (from the list provided) that the current user cannot request the catalog item on behalf of.
        Useful before New-SNOWSCCartItem / New-SNOWSCOrder with -AlsoRequestFor. An empty result means the item can be requested for all of them.
    .OUTPUTS
        PSCustomObject. invalidUsers, the names of users the item cannot be requested for.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCInvalidDelegatedUser
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        (Get-SNOWSCInvalidDelegatedUser -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -User "<user sys_id>","<user sys_id>").invalidUsers
        Returns the names of any users the item cannot be ordered for
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the catalog item
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateCount(1, 50)]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [string[]]
        #The sys_ids of the users to check
        $User
    )
    Begin {
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = "api/sn_sc/servicecatalog/items/$Sys_ID/get_invalid_delegated_users"
        $Body = @{ sysparm_also_request_for = $User -join ',' } | ConvertTo-Json -Compress
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
        if($Response){
            return $Response.result
        }
    }
}
