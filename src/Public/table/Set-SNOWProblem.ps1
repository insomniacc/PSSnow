function Set-SNOWProblem {
    <#
    .SYNOPSIS
        Updates a problem record in SNOW
    .DESCRIPTION
        Updates a record from the problem table
    .NOTES
        Uses Set-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWProblem
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Set-SNOWProblem -Sys_ID "<sys_id>" -Properties @{"<key>"="<value>"} -verbose
        Updates a specific record in the table problem
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSShouldProcess', '')]
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [boolean]
        $active,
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
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Set-SNOWObject" }

    Begin {
        $table = "problem"
    }
    Process {
        Invoke-SNOWTableUPDATE -table $table -Parameters $PSBoundParameters
    }
}
