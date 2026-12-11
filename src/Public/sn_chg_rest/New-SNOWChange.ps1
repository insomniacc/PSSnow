function New-SNOWChange {
    <#
    .SYNOPSIS
        Creates a change request using the Change Management API
    .DESCRIPTION
        Creates a normal or emergency change (from the default template), a change based on a change model, or a standard change from a standard change template.
        Fields that do not exist or cannot be set are ignored by ServiceNow and listed in the response (__meta.ignoredFields).
    .OUTPUTS
        PSCustomObject. The created change request (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWChange
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        New-SNOWChange -Type Emergency -Properties @{short_description = "Patch CVE-2026-0001"; cmdb_ci = "<ci sys_id>"} -PassThru
        Creates an emergency change
    .EXAMPLE
        Get-SNOWStandardChangeTemplate -TextSearch "Reboot" | Select-Object -First 1 | ForEach-Object { New-SNOWChange -StandardTemplate $_.sys_id -Properties @{short_description = "Reboot lnx01"} -PassThru }
        Creates a standard change from a template
    .EXAMPLE
        New-SNOWChange -Model "Normal" -Properties @{short_description = "Upgrade database"} -PassThru
        Creates a change based on a change model (name or sys_id)
    #>
    [CmdletBinding(SupportsShouldProcess, DefaultParameterSetName='Type')]
    param(
        [Parameter(ParameterSetName='Type')]
        [ValidateSet('Normal','Emergency')]
        [string]
        #The type of change to create from the default template
        $Type = 'Normal',
        [Parameter(Mandatory, ParameterSetName='Model')]
        [string]
        #The change model name or sys_id (see Get-SNOWChangeModel)
        $Model,
        [Parameter(Mandatory, ParameterSetName='Template')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of a standard change template (see Get-SNOWStandardChangeTemplate)
        $StandardTemplate,
        [Parameter()]
        [hashtable]
        #Field names and values for the new change
        $Properties,
        [Parameter()]
        [ValidateSet("true","false","all")]
        [string]
        #Returns field values (false, default), display values (true) or both as objects with value and display_value (all)
        $DisplayValue = "false",
        [Parameter()]
        [switch]
        #Returns the created change
        $PassThru
    )
    Begin {
        $BaseURL = "api/sn_chg_rest/change"
    }
    Process {
        $URI = switch($PSCmdlet.ParameterSetName){
            'Type'     { "$BaseURL/$($Type.ToLower())" }
            'Model'    { $BaseURL }
            'Template' { "$BaseURL/standard/$StandardTemplate" }
        }
        $Fields = if($Properties){ $Properties.Clone() }else{ @{} }
        #? chg_model (name or sys_id) is only accepted in the body, as a query parameter it is rejected as invalid
        if($PSCmdlet.ParameterSetName -eq 'Model'){
            $Fields.chg_model = $Model
        }
        $Body = $Fields | ConvertTo-Json -Depth 10 -Compress

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return ($Response.result | ConvertFrom-SNOWDisplayValue -DisplayValue $DisplayValue)
            }
        }
    }
}
