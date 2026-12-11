function Set-SNOWPagination {
    <#
    .SYNOPSIS
        Sets the page size used for paginated calls in the current session.
    .DESCRIPTION
        Applies module scope pagination for PSSnow. This controls how many records are requested per call when commands automatically paginate (default 1000).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWPagination
    .EXAMPLE
        Set-SNOWPagination -Limit 2000
        Any pagination after this command will be set to 2000 until the session ends or the pagination is changed again.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [ValidateRange(1, 10000)]
        [int]
        #Records per page. SNOW applies a maximum of 10000 by default.
        $Limit
    )

    Write-Verbose "Setting pagination to $Limit"
    $Script:SNOWPaginationDefault = $Limit
}
