function Test-SNOWSCItemDelegation {
    <#
    .SYNOPSIS
        Checks whether a catalog item can be requested for a user
    .DESCRIPTION
        Returns $true if the specified user has the rights to acquire the catalog item (so it can be requested on their behalf), otherwise $false.
        Use Get-SNOWSCInvalidDelegatedUser to check several users at once.
    .OUTPUTS
        Boolean.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Test-SNOWSCItemDelegation
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Test-SNOWSCItemDelegation -Sys_ID "04b7e94b4f7b4200086eeed18110c7fd" -User "62826bf03710200044e0bfc8bcbe5df1"
        Returns $true if the item can be requested for the user
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the catalog item
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the user
        $User
    )
    Process {
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI "api/sn_sc/servicecatalog/items/$Sys_ID/delegation/$User"
        if($Response){
            #? The documentation describes result as a boolean but the sample nests it as result.result
            $Result = $Response.result
            if($Result.PSObject.Properties.Name -contains 'result'){
                $Result = $Result.result
            }
            return "$Result" -eq 'true'
        }
    }
}
