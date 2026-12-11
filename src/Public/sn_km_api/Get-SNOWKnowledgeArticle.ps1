function Get-SNOWKnowledgeArticle {
    <#
    .SYNOPSIS
        Searches and retrieves knowledge articles
    .DESCRIPTION
        Uses the Knowledge Management API to search articles, list featured or most viewed articles, or return a single article including its full content.
        Requires the Knowledge API (sn_km_api) plugin. Get-SNOWObject -Table kb_knowledge can be used to query the table directly.
    .OUTPUTS
        PSCustomObject. The article/s. Searches return id, number, title, snippet etc, a single article also includes the full content (HTML, or a list of label/content sections for template based articles) and attachments.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticle
    .LINK
        https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest
    .EXAMPLE
        Get-SNOWKnowledgeArticle -Search "vpn" -Filter "workflow_state=published" -Limit 5
        Searches published articles for 'vpn'
    .EXAMPLE
        (Get-SNOWKnowledgeArticle -Article "KB0010001").content
        Returns the full HTML content of an article by number (or sys_id)
    .EXAMPLE
        Get-SNOWKnowledgeArticle -Search "printer" -Limit 1 | Get-SNOWKnowledgeArticle
        Searches for an article and returns its full content
    .EXAMPLE
        Get-SNOWKnowledgeArticle -MostViewed -Limit 10
        Returns the 10 most viewed articles
    #>
    [CmdletBinding(DefaultParameterSetName='Search')]
    param(
        [Parameter(Mandatory, ParameterSetName='Article', ValueFromPipelineByPropertyName)]
        [alias('number','sys_id')]
        [string]
        #The number (e.g KB0010001) or sys_id of an article. Search results can be piped in.
        $Article,
        [Parameter(ParameterSetName='Search')]
        [string]
        #Text to search for
        $Search,
        [Parameter(ParameterSetName='Search')]
        [string]
        #An encoded query to filter the results, e.g workflow_state=published
        $Filter,
        [Parameter(Mandatory, ParameterSetName='Featured')]
        [switch]
        #Returns featured articles
        $Featured,
        [Parameter(Mandatory, ParameterSetName='MostViewed')]
        [switch]
        #Returns the most viewed articles
        $MostViewed,
        [Parameter()]
        [string[]]
        #Additional kb_knowledge fields to return (in the 'fields' property)
        $Fields,
        [Parameter(ParameterSetName='Search')]
        [Parameter(ParameterSetName='Featured')]
        [Parameter(ParameterSetName='MostViewed')]
        [ValidateScript({ $_ | ForEach-Object { $_ | Confirm-SysID -ValidateScript } })]
        [string[]]
        #Only return articles from these knowledge bases (sys_ids)
        $KnowledgeBase,
        [Parameter()]
        [string[]]
        #Two letter language code/s (ISO 639-1), or 'all'. For a single article this only applies when -Article is a number.
        $Language,
        [Parameter(ParameterSetName='Search')]
        [Parameter(ParameterSetName='Featured')]
        [Parameter(ParameterSetName='MostViewed')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Maximum number of articles to return (ServiceNow default 30)
        $Limit,
        [Parameter(ParameterSetName='Search')]
        [Parameter(ParameterSetName='Featured')]
        [Parameter(ParameterSetName='MostViewed')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of articles to skip
        $Offset,
        [Parameter(ParameterSetName='Article')]
        [switch]
        #Increments the view count of the article
        $UpdateView
    )
    Begin {
        $BaseURL = "api/sn_km_api/knowledge/articles"
    }
    Process {
        $URI = if($Article){
            #Search results identify articles as kb_knowledge:<sys_id>
            "$BaseURL/$($Article -replace '^kb_knowledge:')"
        }elseif($Featured.IsPresent){
            "$BaseURL/featured"
        }elseif($MostViewed.IsPresent){
            "$BaseURL/most_viewed"
        }else{
            $BaseURL
        }
        $QueryParameters = [ordered]@{
            query    = $Search
            filter   = $Filter
            fields   = $Fields -join ','
            kb       = $KnowledgeBase -join ','
            language = $Language -join ','
            limit    = $(if($Limit){ $Limit })
            offset   = $(if($Offset){ $Offset })
        }
        if($UpdateView.IsPresent){
            #Any value of update_view increments the view count
            $QueryParameters.update_view = 'true'
        }
        $URI = ConvertTo-QueryString -BaseURL $URI -QueryParameters $QueryParameters

        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            if($PSCmdlet.ParameterSetName -eq 'Article'){
                #? A missing (or unreadable) article returns 200 with only an error_msg
                if($Response.result.error_msg){
                    Write-Error -Message "$($Response.result.error_msg): $Article" -Category ObjectNotFound -TargetObject $Article
                    return
                }
                return $Response.result
            }
            return $Response.result.articles
        }
    }
}
