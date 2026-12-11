function ConvertFrom-SNOWJson {
    <#
        Converts a JSON response without failing: returns @{ Failed = $false; Value } or @{ Failed = $true; Message }.
        A caught ConvertFrom-Json error is still added to the -ErrorVariable of every calling command, so it runs in a nested pipeline (see Invoke-SNOWIsolatedRequest).
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]
        $Json
    )

    $PowerShell = [powershell]::Create([System.Management.Automation.RunspaceMode]::CurrentRunspace)
    try{
        [void]$PowerShell.AddScript('param($Json) try{ [PSCustomObject]@{ Failed = $false; Value = ($Json | ConvertFrom-Json -ErrorAction Stop) } }catch{ [PSCustomObject]@{ Failed = $true; Message = $_.Exception.Message } }').AddArgument($Json)
        $PowerShell.Invoke()[0]
    }finally{
        $PowerShell.Dispose()
    }
}