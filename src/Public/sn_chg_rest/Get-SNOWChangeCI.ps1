function Get-SNOWChangeCI {
    <#
    .SYNOPSIS
        Retrieves the CIs associated with a change request
    .DESCRIPTION
        Returns the affected CIs, impacted services or service offerings associated with a change request.
    .OUTPUTS
        PSCustomObject. The associated CI record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeCI
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Get-SNOWChangeCI -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -AssociationType Affected
        Returns the affected CIs for the change
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateSet('Affected','Impacted','Offering')]
        [string]
        #The type of association: affected CIs, impacted services or service offerings
        $AssociationType,
        [Parameter()]
        [string]
        #An encoded query, can be copied directly from the snow web gui
        $Query,
        [Parameter()]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of records to return
        $Limit,
        [Parameter()]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of records to skip
        $Offset,
        [Parameter()]
        [ValidateSet("true","false","all")]
        [string]
        #Returns field values (false, default), display values (true) or both as objects with value and display_value (all)
        $DisplayValue = "false"
    )
    Process {
        $URI = ConvertTo-QueryString -BaseURL "api/sn_chg_rest/change/$Sys_ID/ci" -QueryParameters ([ordered]@{
            association_type = $AssociationType.ToLower()
            sysparm_query    = $Query
            sysparm_limit    = $(if($Limit){ $Limit })
            sysparm_offset   = $(if($Offset){ $Offset })
        })

        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            #? The Change Management API returns one record more than sysparm_limit
            $Result = @($Response.result)
            if($Limit -and $Result.Count -gt $Limit){
                $Result = $Result[0..($Limit - 1)]
            }
            return ($Result | ConvertFrom-SNOWDisplayValue -DisplayValue $DisplayValue)
        }
    }
}
