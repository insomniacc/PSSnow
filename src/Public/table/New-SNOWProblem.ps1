function New-SNOWProblem {
    <#
    .SYNOPSIS
        Creates a problem record in SNOW
    .DESCRIPTION
        Creates a record in the problem table
    .NOTES
        Uses New-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWProblem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        New-SNOWProblem -Properties @{"<key>"="<value>"} -PassThru
        Creates a single record in problem and returns the new record with SysID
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
        $category,
        [Parameter()]
        [string]
        $cause_notes,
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
        $company,
        [Parameter()]
        [string]
        $description,
        [Parameter()]
        [string]
        $first_reported_by_task,
        [Parameter()]
        [string]
        $fix_notes,
        [Parameter()]
        [string]
        $impact,
        [Parameter()]
        [boolean]
        $known_error,
        [Parameter()]
        [string]
        $location,
        [Parameter()]
        [string]
        $opened_by,
        [Parameter()]
        [string]
        $parent,
        [Parameter()]
        [string]
        $priority,
        [Parameter()]
        [string]
        $problem_state,
        [Parameter()]
        [string]
        $related_incidents,
        [Parameter()]
        [string]
        $resolution_code,
        [Parameter()]
        [alias('change_request')]
        [string]
        $rfc,
        [Parameter()]
        [string]
        $short_description,
        [Parameter()]
        [string]
        $state,
        [Parameter()]
        [string]
        $subcategory,
        [Parameter()]
        [string]
        $urgency,
        [Parameter()]
        [string]
        $watch_list,
        [Parameter()]
        [string]
        $work_notes,
        [Parameter()]
        [string]
        $workaround
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "New-SNOWObject" }

    Begin {
        $table = "problem"
    }
    Process {
        Invoke-SNOWTableCREATE -table $table -Parameters $PSBoundParameters
    }
}
