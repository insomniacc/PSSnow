function Set-SNOWAttachmentAttribute {
    <#
    .SYNOPSIS
        Updates an attribute of an attachment
    .DESCRIPTION
        Changes the value of an existing attachment attribute. Use New-SNOWAttachmentAttribute to add a new attribute.
    .OUTPUTS
        PSCustomObject. The updated attribute (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWAttachmentAttribute
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        Set-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -Key "alt_text" -Value "Network diagram of the Leeds office"
        Updates the alt text of an image attachment
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','attachment_sys_id')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The key of the attribute
        $Key,
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]
        #The new value of the attribute
        $Value,
        [Parameter()]
        [switch]
        #Returns the updated attribute
        $PassThru
    )
    Process {
        if($PSCmdlet.ShouldProcess($Sys_ID,"Update attribute $Key")){
            $Body = @{ value = $Value } | ConvertTo-Json -Compress
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method PUT -URI "api/now/v1/attachment/$Sys_ID/attributes/$([System.Uri]::EscapeDataString($Key))" -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
