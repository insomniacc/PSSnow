function Get-SNOWAttachmentAttribute {
    <#
    .SYNOPSIS
        Retrieves the attributes of an attachment
    .DESCRIPTION
        Returns all attributes (key value pairs, e.g alt text) of an attachment, or a single attribute with -Key.
        Each attribute includes attachment_sys_id so it can be piped to Set-SNOWAttachmentAttribute or Remove-SNOWAttachmentAttribute.
    .OUTPUTS
        PSCustomObject. key, value and attachment_sys_id.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachmentAttribute
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        Get-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0"
        Returns all attributes of an attachment
    .EXAMPLE
        Get-SNOWIncident -number "INC0010001" | Get-SNOWAttachment | Get-SNOWAttachmentAttribute -Key "alt_text"
        Returns the alt_text attribute of each attachment on an incident
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','attachment_sys_id')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]
        #The key of a single attribute to return
        $Key
    )
    Process {
        $URI = "api/now/v1/attachment/$Sys_ID/attributes"
        if($Key){
            $URI += "/$([System.Uri]::EscapeDataString($Key))"
        }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            foreach($Attribute in @($Response.result)){
                $Attribute | Add-Member -NotePropertyName attachment_sys_id -NotePropertyValue $Sys_ID -Force -PassThru
            }
        }
    }
}
