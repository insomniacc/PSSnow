function Get-SNOWSCVariableDisplayValue {
    <#
    .SYNOPSIS
        Retrieves the display value of a catalog variable
    .DESCRIPTION
        Returns the display value for a value of a catalog variable, e.g the name of the user a reference variable points to.
    .OUTPUTS
        String.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCVariableDisplayValue
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Get-SNOWSCVariableDisplayValue -Sys_ID "2a3947a10a0a020e007f12648f8790c0" -Value "62826bf03710200044e0bfc8bcbe5df1"
        Returns the display value of a user reference variable, e.g "Abel Tuter (Architect)"
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the variable (item_option_new)
        $Sys_ID,
        [Parameter(Mandatory)]
        [string]
        #The value to get the display value for, e.g the sys_id of the referenced record
        $Value
    )
    Process {
        $Body = @{ sysparm_value = $Value } | ConvertTo-Json -Compress
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/sn_sc/servicecatalog/variables/$Sys_ID/display_value" -Body $Body -ContentType "application/json;charset=utf-8"
        if($Response){
            return $Response.result
        }
    }
}
