function Get-SNOWSystemProxy {
    <#
        Returns the system proxy (Windows proxy settings, including bypass lists and PAC/WPAD), as a function so it can be mocked in tests
    #>
    [CmdletBinding()]
    [OutputType([System.Net.IWebProxy])]
    param()
    [System.Net.WebRequest]::GetSystemWebProxy()
}
