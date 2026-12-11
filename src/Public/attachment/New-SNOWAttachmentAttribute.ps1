function New-SNOWAttachmentAttribute {
    <#
    .SYNOPSIS
        Adds an attribute to an attachment
    .DESCRIPTION
        Adds a key value attribute to an attachment, e.g alt text for an image. Use Set-SNOWAttachmentAttribute to change an existing attribute.
    .OUTPUTS
        PSCustomObject. The created attribute (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/New-SNOWAttachmentAttribute
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        New-SNOWAttachmentAttribute -Sys_ID "a3af695b0a0006871b657c200acf62e0" -Key "alt_text" -Value "Network diagram of the London office"
        Adds alt text to an image attachment
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID','attachment_sys_id')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The key of the attribute
        $Key,
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string]
        #The value of the attribute
        $Value,
        [Parameter()]
        [switch]
        #Returns the created attribute
        $PassThru
    )
    Process {
        if($PSCmdlet.ShouldProcess($Sys_ID,"Add attribute $Key")){
            $Body = [ordered]@{ key = $Key; value = $Value } | ConvertTo-Json -Compress
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/now/v1/attachment/$Sys_ID/attributes" -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
