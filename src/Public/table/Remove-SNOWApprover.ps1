function Remove-SNOWApprover {
    <#
    .SYNOPSIS
        Removes a sysapproval_approver record in SNOW
    .DESCRIPTION
        Removes an approval from the sysapproval_approver table
    .NOTES
        Uses Remove-SNOWObject as a template function.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWApprover
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Remove-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1"
        Removes a specific approval
    .EXAMPLE
        $RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
        Get-SNOWApprover -sysapproval $RITM.sys_id -state "requested" | Remove-SNOWApprover -Confirm:$false
        Removes the outstanding approvals on a requested item
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSShouldProcess", "")]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param ()
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Remove-SNOWObject" }

    Begin {
        $table = "sysapproval_approver"
    }
    Process {
        Invoke-SNOWTableDELETE -table $table -Parameters $PSBoundParameters
    }
}
