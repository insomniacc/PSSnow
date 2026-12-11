function New-SNOWApprover {
    <#
    .SYNOPSIS
        Creates a sysapproval_approver record in SNOW
    .DESCRIPTION
        Adds an approver to a request, requested item, catalog task, change request or standard change proposal.
        ServiceNow only lets approver and sysapproval be set when the approval is created, and (out of the box) only for those task types: for any other task (e.g an incident) the approval is created with both fields empty, without an error. With -PassThru a warning is written when this happens.
        The approval is linked to the task with -sysapproval, which is required. document_id cannot be set through the Table API (its write ACL needs the maint role), so approvals on non task records cannot be created this way.
        The approver cannot be changed afterwards: to reassign an approval, remove it and add a new one.
        Adding an approval does not change the task's own approval field or start its flow or workflow; whether approving it moves the task on depends on how that task is processed.
    .NOTES
        Uses New-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWApprover
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        $RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
        $Approver = Get-SNOWUser -user_name "abel.tuter"
        New-SNOWApprover -sysapproval $RITM.sys_id -approver $Approver.sys_id -source_table "sc_req_item" -state "requested" -PassThru
        Adds Abel Tuter as an approver on a requested item
    .EXAMPLE
        New-SNOWApprover -sysapproval "CHG0030001" -approver "Abel Tuter" -source_table "change_request" -state "requested" -InputDisplayValue -PassThru
        Adds an approver to a change request using display values
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [string]
        #The sys_id of the user who approves (or their name, with -InputDisplayValue). Can only be set when the approval is created
        $approver,
        [Parameter()]
        [string]
        #Comments added to the approval
        $comments,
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
        #The approval state: 'not requested', requested, approved, rejected, cancelled or not_required
        $state,
        [Parameter()]
        [string]
        #The sys_id of the task to approve (or its number, with -InputDisplayValue): a request, requested item, catalog task, change request or standard change proposal. Required, either as this parameter or in -Properties
        $sysapproval
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "New-SNOWObject" }

    Begin {
        $table = "sysapproval_approver"
    }
    Process {
        if(-not $sysapproval -and -not ($PSBoundParameters.Properties -and $PSBoundParameters.Properties['sysapproval'])){
            Write-Error -Message "-sysapproval is required: the sys_id of the task to approve. Approvals created without it lose their approver." -Category InvalidArgument -ErrorId 'SNOWApproverNoTask'
            return
        }
        $Result = Invoke-SNOWTableCREATE -table $table -Parameters $PSBoundParameters
        if($Result -and -not $PSBoundParameters.AsBatchRequest){
            #? ServiceNow's field ACLs drop approver and sysapproval without an error when the task type is not supported
            $Dropped = foreach($Field in 'sysapproval','approver'){
                $Value = $Result.$Field
                if($Value -and $Value.PSObject.Properties['value']){ $Value = $Value.value }
                if(-not $Value -and ($PSBoundParameters.ContainsKey($Field) -or ($PSBoundParameters.Properties -and $PSBoundParameters.Properties[$Field]))){ $Field }
            }
            if($Dropped){
                Write-Warning "ServiceNow did not save $($Dropped -join ' and ') on approval $($Result.sys_id). They can only be set for a request, requested item, catalog task, change request or standard change proposal."
            }
        }
        $Result
    }
}
