function Get-SNOWStandardChangeTemplate {
    <#
    .SYNOPSIS
        Retrieves standard change templates
    .DESCRIPTION
        Returns standard change templates using the Change Management API, or a specific one by sys_id.
    .OUTPUTS
        PSCustomObject. The record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWStandardChangeTemplate
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Get-SNOWStandardChangeTemplate -TextSearch "reboot"
        Finds standard change templates, which can be used with New-SNOWChange -StandardTemplate
    #>
    [CmdletBinding(DefaultParameterSetName='List')]
    param(
        [Parameter(Mandatory, ParameterSetName='Record', ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of a specific record
        $Sys_ID,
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
        $BaseURL = "api/sn_chg_rest/change/standard/template"
    }
    Process {
        if($Sys_ID){
            $URI = "$BaseURL/$Sys_ID"
        }else{
            $URI = ConvertTo-QueryString -BaseURL $BaseURL -QueryParameters ([ordered]@{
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
