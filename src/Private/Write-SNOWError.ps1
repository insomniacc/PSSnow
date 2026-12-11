function Write-SNOWError {
    <#
        Writes a non-terminating error attributed to the PSSnow command the user called (e.g Set-SNOWUser rather than Invoke-SNOWWebRequest),
        so the error shows the user's own line and the FullyQualifiedErrorId ends with that command's name.
        Callers inside the module detect the error with -ErrorVariable instead of catching and re-writing it, which would add duplicates to the user's -ErrorVariable.
        -ErrorAction Stop on the public command still turns it into a terminating error.
    #>
    #? $MyInvocation is replaced on purpose (see below), the analyzer does not see ErrorRecord used inside the scriptblock
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidAssignmentToAutomaticVariable', '')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '')]
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    $ModuleName = $ExecutionContext.SessionState.Module.Name
    $Outer = @(Get-PSCallStack | Where-Object { $_.InvocationInfo.MyCommand.Module.Name -eq $ModuleName })[-1].InvocationInfo

    #? Write-Error takes the invocation details from $MyInvocation (PS 5.1 still shows [Write-Error] in CategoryInfo)
    & {
        $MyInvocation = $Outer
        Write-Error -ErrorRecord $ErrorRecord
    }
}
