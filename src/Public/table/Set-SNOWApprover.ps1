function Set-SNOWApprover {
    <#
    .SYNOPSIS
        Updates a sysapproval_approver record in SNOW
    .DESCRIPTION
        Updates an approval in the sysapproval_approver table, e.g to approve or reject it, or change the decision.
        ServiceNow ignores changes to approver and sysapproval after the approval is created, without an error: to reassign an approval, remove it (Remove-SNOWApprover) and add a new one (New-SNOWApprover).
    .NOTES
        Uses Set-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWApprover
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Set-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1" -state "approved" -comments "Approved, budget confirmed" -PassThru
        Approves an approval with a comment
    .EXAMPLE
        $RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
        $Approver = Get-SNOWUser -user_name "abel.tuter"
        Get-SNOWApprover -sysapproval $RITM.sys_id -approver $Approver.sys_id | Set-SNOWApprover -state "rejected" -comments "Not needed, a spare laptop is available"
        Changes a user's decision on a requested item to rejected
    .EXAMPLE
        $Approval = Get-SNOWApprover -Sys_ID "8a4b5ce283c1d310c0b374f6feaad3a1"
        New-SNOWApprover -sysapproval $Approval.sysapproval.value -approver (Get-SNOWUser -user_name "beth.anglin").sys_id -state "requested"
        Remove-SNOWApprover -Sys_ID $Approval.sys_id -Confirm:$false
        Reassigns an approval to another user (the approver of an existing approval cannot be changed)
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [string]
        #Value for the 'approver' field. ServiceNow ignores it after the approval is created, remove the approval and add a new one to reassign it
        $approver,
        [Parameter()]
        [string]
        #Comments added to the approval, e.g the reason for a decision
        $comments,
        [Parameter()]
        [string]
        #Value for the 'document_id' field. ServiceNow does not save it through the Table API (its write ACL needs the maint role)
        $document_id,
        [Parameter()]
        [string]
        #The date and time the approval is due, in the format yyyy-MM-dd HH:mm:ss
        $due_date,
        [Parameter()]
        [string]
        #The date and time the approval is expected to start, in the format yyyy-MM-dd HH:mm:ss
        $expected_start,
        [Parameter()]
        [string]
        #The sys_id of the group approval (sysapproval_group) this approval belongs to
        $group,
        [Parameter()]
        [string]
        #The table of the task being approved, e.g sc_req_item or change_request
        $source_table,
        [Parameter()]
        [string]
        #The approval state, i.e the decision: 'not requested', requested, approved, rejected, cancelled or not_required
        $state,
        [Parameter()]
        [string]
        #Value for the 'sysapproval' field. ServiceNow ignores it after the approval is created
        $sysapproval
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Set-SNOWObject" }

    Begin {
        $table = "sysapproval_approver"
    }
    Process {
        Invoke-SNOWTableUPDATE -table $table -Parameters $PSBoundParameters
    }
}
