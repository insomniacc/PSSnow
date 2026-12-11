function Get-SNOWChange {
    <#
    .SYNOPSIS
        Retrieves change requests using the Change Management API
    .DESCRIPTION
        Returns change requests, optionally filtered by type (normal, emergency, standard). Use -DisplayValue to return display values.
        Get-SNOWChangeRequest can be used to query the change_request table directly.
    .OUTPUTS
        PSCustomObject. The change request record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChange
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Get-SNOWChange -Type Emergency -Query "active=true" -Limit 10
        Returns up to 10 active emergency changes
    .EXAMPLE
        Get-SNOWChange -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -DisplayValue true
        Returns a specific change with display values (e.g names rather than sys_ids for reference fields)
    .EXAMPLE
        Get-SNOWChange -Query "number=CHG0030001" | Set-SNOWChange -Properties @{work_notes = "Updated from PowerShell"}
        Changes can be piped into other change commands
    #>
    [CmdletBinding(DefaultParameterSetName='List')]
    param(
        [Parameter(Mandatory, ParameterSetName='Change', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of a change request
        $Sys_ID,
        [Parameter()]
        [ValidateSet('Normal','Emergency','Standard')]
        [string]
        #Only return changes of this type
        $Type,
        [Parameter(ParameterSetName='List')]
        [string]
        #An encoded query, can be copied directly from the snow web gui
        $Query,
        [Parameter(ParameterSetName='List')]
        [string]
        #Text to search for
        $TextSearch,
        [Parameter(ParameterSetName='List')]
        [string]
        #Field to order the results by
        $Order,
        [Parameter(ParameterSetName='List')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of records to return (ServiceNow default 500)
        $Limit,
        [Parameter(ParameterSetName='List')]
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
    Begin {
        $BaseURL = "api/sn_chg_rest/change"
    }
    Process {
        $URI = if($Type){ "$BaseURL/$($Type.ToLower())" }else{ $BaseURL }
        if($Sys_ID){
            $URI = "$URI/$Sys_ID"
        }else{
            $URI = ConvertTo-QueryString -BaseURL $URI -QueryParameters ([ordered]@{
                sysparm_query  = $Query
                textSearch     = $TextSearch
                order          = $Order
                sysparm_limit  = $(if($Limit){ $Limit })
                sysparm_offset = $(if($Offset){ $Offset })
            })
        }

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
