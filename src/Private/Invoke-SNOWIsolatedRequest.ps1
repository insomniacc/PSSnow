function Invoke-SNOWIsolatedRequest {
    <#
        Runs Invoke-RestMethod / Invoke-WebRequest and returns an object describing the outcome instead of throwing.
        Any exception caught inside a function (even in a try/catch) is still added to the -ErrorVariable of every calling command,
        so the call runs in a nested pipeline to keep failures that are handled (retries, token grant fallback) out of the user's -ErrorVariable.

        Returns @{ Failed = $false; Response } or @{ Failed = $true; ErrorRecord; StatusCode; Body; Json; Headers }
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [hashtable]
        $Parameters,
        [switch]
        $UseRestMethod,
        [string[]]
        #Response headers to return on failure, e.g X-RateLimit-Reset
        $FailureHeaders = @()
    )

    #? Defined here so it is bound to the module, keeping mocks of Invoke-RestMethod / Invoke-WebRequest in module scope working
    $Call = {
        param($Parameters, $UseRestMethod, $FailureHeaders, $VerbosePref)
        $VerbosePreference = $VerbosePref
        $ProgressPreference = 'SilentlyContinue'
        try{
            $Response = if($UseRestMethod){
                Invoke-RestMethod @Parameters -ErrorAction Stop
            }else{
                Invoke-WebRequest @Parameters -ErrorAction Stop
            }
            [PSCustomObject]@{ Failed = $false; Response = $Response }
        }catch{
            $ErrorRecord = $_
            $HttpResponse = $ErrorRecord.Exception.Response

            $Body = $ErrorRecord.ErrorDetails.Message
            #? PS 5.1 leaves ErrorDetails empty, the body has to be read from the WebException response stream
            if(-not $Body -and $HttpResponse -and $HttpResponse.PSObject.Methods['GetResponseStream']){
                $Body = try{
                    $Stream = $HttpResponse.GetResponseStream()
                    if($Stream.CanSeek){ $Stream.Position = 0 }
                    ([System.IO.StreamReader]::new($Stream)).ReadToEnd()
                }catch{ $null }
            }
            $Json = try{ ConvertFrom-Json $Body -ErrorAction Stop }catch{ $null }

            $Headers = @{}
            foreach($Name in $FailureHeaders){
                #? PS Core throws for a missing header, PS 5.1 returns null
                $Headers[$Name] = try{ "$($HttpResponse.Headers.GetValues($Name))" }catch{ $null }
            }

            [PSCustomObject]@{
                Failed      = $true
                ErrorRecord = $ErrorRecord
                StatusCode  = [int]$HttpResponse.StatusCode
                Body        = $Body
                Json        = $Json
                Headers     = $Headers
            }
        }
    }

    $PowerShell = [powershell]::Create([System.Management.Automation.RunspaceMode]::CurrentRunspace)
    try{
        [void]$PowerShell.AddScript('param($Call, $Parameters, $UseRestMethod, $FailureHeaders, $VerbosePref) & $Call $Parameters $UseRestMethod $FailureHeaders $VerbosePref').
            AddArgument($Call).AddArgument($Parameters).AddArgument($UseRestMethod.IsPresent).AddArgument($FailureHeaders).AddArgument($VerbosePreference)
        $Output = $PowerShell.Invoke()
        foreach($Record in $PowerShell.Streams.Verbose){ Write-Verbose $Record.Message }
        foreach($Record in $PowerShell.Streams.Warning){ Write-Warning $Record.Message }
        $Output[0]
    }finally{
        $PowerShell.Dispose()
    }
}
