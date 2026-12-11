function Remove-SNOWAttachmentAttribute {
    <#
    .SYNOPSIS
        Removes attributes from an attachment
    .DESCRIPTION
        Deletes a single attribute of an attachment with -Key, or all of its attributes with -All.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Remove-SNOWAttachmentAttribute
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        Remove-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -Key "alt_text"
        Removes the alt text from an attachment
    .EXAMPLE
        Remove-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -All -Confirm:$false
        Removes all attributes from an attachment
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact='High', DefaultParameterSetName='Key')]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','attachment_sys_id')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter(Mandatory, ParameterSetName='Key', ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The key of the attribute to remove
        $Key,
        [Parameter(Mandatory, ParameterSetName='All')]
        [switch]
        #Removes all attributes from the attachment
        $All
    )
    Process {
        if($All.IsPresent){
            $URI = "api/now/v1/attachment/$Sys_ID/attributes"
            $Action = 'Remove all attributes'
        }else{
            $URI = "api/now/v1/attachment/$Sys_ID/attributes/$([System.Uri]::EscapeDataString($Key))"
            $Action = "Remove attribute $Key"
        }
        if($PSCmdlet.ShouldProcess($Sys_ID,$Action)){
            Invoke-SNOWWebRequest -UseRestMethod -Method DELETE -URI $URI | Out-Null
        }
    }
}
