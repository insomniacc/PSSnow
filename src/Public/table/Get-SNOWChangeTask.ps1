function Get-SNOWChangeTask {
    <#
    .SYNOPSIS
        Retrieves a change_task record from SNOW
    .DESCRIPTION
        Gets a record from the change_task table
    .NOTES
        Uses Get-SNOWObject as a template function.
    .OUTPUTS
        PSCustomObject. The full table record/s.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWChangeTask
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Get-SNOWChangeTask -change_request "<sys_id>"
        Returns all change tasks for a change request
    .EXAMPLE
        Get-SNOWChangeTask -limit 1 -verbose
        Returns a single record from change_task
    #>

    [CmdletBinding()]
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
        $change_request,
        [Parameter()]
        [string]
        $change_task_type,
        [Parameter()]
        [alias('configuration_item')]
        [string]
        $cmdb_ci,
        [Parameter()]
        [string]
        $number,
        [Parameter()]
        [boolean]
        $on_hold,
        [Parameter()]
        [string]
        $opened_by,
        [Parameter()]
        [string]
        $priority,
        [Parameter()]
        [string]
        $short_description,
        [Parameter()]
        [string]
        $state
    )
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Get-SNOWObject" }

    Begin {
        $table = "change_task"
    }
    Process {
        Invoke-SNOWTableREAD -table $table -Parameters $PSBoundParameters
    }
}
