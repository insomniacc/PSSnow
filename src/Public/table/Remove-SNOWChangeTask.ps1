function Remove-SNOWChangeTask {
    <#
    .SYNOPSIS
        Removes a change_task record in SNOW
    .DESCRIPTION
        Removes a record from the change_task table
    .NOTES
        Uses Remove-SNOWObject as a template function.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWChangeTask
    .LINK
        https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest
    .EXAMPLE
        Remove-SNOWChangeTask -Sys_ID "<sys_id>"
        Removes a specific record in the table change_task
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSShouldProcess", "")]
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High')]
    param ()
    DynamicParam { Import-DefaultParamSet -TemplateFunction "Remove-SNOWObject" }

    Begin {
        $table = "change_task"
    }
    Process {
        Invoke-SNOWTableDELETE -table $table -Parameters $PSBoundParameters
    }
}
