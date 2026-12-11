function Set-SNOWChangeApproval {
    <#
    .SYNOPSIS
        Approves or rejects a change request
    .DESCRIPTION
        Approves or rejects the current user's approval for a change request.
    .OUTPUTS
        PSCustomObject. The approval result (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWChangeApproval
    .LINK
        https://docs.servicenow.com/csh?topicname=change-management-api.html&version=latest
    .EXAMPLE
        Set-SNOWChangeApproval -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -State Approved
        Approves the change
    .EXAMPLE
        Set-SNOWChangeApproval -Sys_ID "c83c5e5347c12200e0ef563dbb9a7190" -State Rejected -Comments "Backout plan missing"
        Rejects the change, comments are required when rejecting
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the change request
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateSet('Approved','Rejected')]
        [string]
        #The approval decision
        $State,
        [Parameter()]
        [string]
        #Approval comments, required when rejecting
        $Comments,
        [Parameter()]
        [switch]
        #Returns the result
        $PassThru
    )
    Process {
        if($State -eq 'Rejected' -and [string]::IsNullOrWhiteSpace($Comments)){
            Throw "-Comments must be provided when rejecting a change"
        }

        $URI = "api/sn_chg_rest/change/$Sys_ID/approvals"
        $Body = @{ state = $State.ToLower() }
        if($Comments){
            $Body.comments = $Comments
        }
        $Body = $Body | ConvertTo-Json -Compress

        if($PSCmdlet.ShouldProcess($URI, $State)){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
