function Get-SNOWKnowledgeArticleAttachment {
    <#
    .SYNOPSIS
        Downloads an attachment of a knowledge article
    .DESCRIPTION
        Downloads a knowledge article attachment using the Knowledge Management API, as a byte array or saved to a file with -OutFile.
        The attachments of an article are listed in the 'attachments' property of Get-SNOWKnowledgeArticle -Article.
    .OUTPUTS
        Byte[]. The file content, or a FileInfo with -OutFile.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWKnowledgeArticleAttachment
    .LINK
        https://docs.servicenow.com/csh?topicname=knowledge-api.html&version=latest
    .EXAMPLE
        $Article = Get-SNOWKnowledgeArticle -Article "KB0010001"
        $Article.attachments | Get-SNOWKnowledgeArticleAttachment -Article $Article.sys_id -OutFile { "C:\temp\$($_.file_name)" }
        Saves all attachments of an article
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of the knowledge article
        $Article,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter(ValueFromPipelineByPropertyName)]
        [string]
        #Saves the attachment to this file path
        $OutFile
    )
    Process {
        $URI = "api/sn_km_api/knowledge/articles/$Article/attachments/$Sys_ID"
        if($OutFile){
            $OutFilePath = $PSCmdlet.GetUnresolvedProviderPathFromPSPath($OutFile)
            $Response = Invoke-SNOWWebRequest -URI $URI -Method GET -Headers @{ Accept = '*/*' } -OutFile $OutFilePath -PassThru
            if($Response){
                return (Get-Item -LiteralPath $OutFilePath)
            }
            return
        }
        #Returned as raw bytes, Invoke-RestMethod would decode binary content as text
        $Response = Invoke-SNOWWebRequest -URI $URI -Method GET -Headers @{ Accept = '*/*' }
        if($Response){
            return ,$Response.RawContentStream.ToArray()
        }
    }
}
