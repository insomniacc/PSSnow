function New-SNOWChangeTask {
    <#
    .SYNOPSIS
        Creates a change_task record in SNOW
    .DESCRIPTION
        Creates a record in the change_task table
    .NOTES
        Uses New-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWChangeTask
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        New-SNOWChangeTask -Properties @{"<key>"="<value>"} -PassThru
        Creates a single record in change_task and returns the new record with SysID
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [string]
        $assigned_to,
        [Parameter()]
        [string]
        $assignment_group,
        [Parameter()]
        [string]
        $change_request,
        [Parameter()]
        [string]
        $change_task_type,
        [Parameter()]
        [string]
        $close_code,
        [Parameter()]
        [string]
        $close_notes,
        [Parameter()]
        [alias('configuration_item')]
        [string]
        $cmdb_ci,
        [Parameter()]
        [alias('additional_comments')]
        [string]
        $comments,
        [Parameter()]
        [string]
        $description,
        [Parameter()]
        [string]
        $expected_start,
        [Parameter()]
        [boolean]
        $on_hold,
        [Parameter()]
        [string]
        $on_hold_reason,
        [Parameter()]
        [string]
        $planned_end_date,
        [Parameter()]
        [string]
        $planned_start_date,
        [Parameter()]
        [string]
        $priority,
        [Parameter()]
        [string]
        $short_description,
        [Parameter()]
        [string]
        $state,
        [Parameter()]
        [string]
        $watch_list,
        [Parameter()]
        [alias('actual_end')]
        [string]
        $work_end,
        [Parameter()]
        [string]
        $work_notes,
        [Parameter()]
        [alias('actual_start')]
        [string]
        $work_start
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "New-SNOWObject" }

    Begin {
        $table = "change_task"
    }
    Process {
        Invoke-SNOWTableCREATE -table $table -Parameters $PSBoundParameters
    }
}
