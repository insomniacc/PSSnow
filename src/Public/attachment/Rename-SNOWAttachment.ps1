function Rename-SNOWAttachment {
    <#
    .SYNOPSIS
        Renames an attachment
    .DESCRIPTION
        Changes the file name of an attachment.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Rename-SNOWAttachment
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        Rename-SNOWAttachment -Sys_ID "a3af695b0a0006871b657c200acf62e0" -NewName "invoice-2026-11.pdf"
        Renames an attachment
    .EXAMPLE
        Get-SNOWIncident -number "INC0010001" | Get-SNOWAttachment | Where-Object file_name -eq "image.png" | Rename-SNOWAttachment -NewName "screenshot.png"
        Renames an attachment on an incident
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        #The sys_id of the attachment
        $Sys_ID,
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        #The new file name
        $NewName,
        [Parameter(ValueFromPipelineByPropertyName)]
        [string]
        #Used for confirmation messages when piping attachment records
        $file_name
    )
    Process {
        $Target = if($file_name){ $file_name }else{ $Sys_ID }
        if($PSCmdlet.ShouldProcess($Target,"Rename to $NewName")){
            $Body = @{ file_name = $NewName } | ConvertTo-Json -Compress
            Invoke-SNOWWebRequest -UseRestMethod -Method PATCH -URI "api/now/v1/attachment/$Sys_ID" -Body $Body -ContentType "application/json;charset=utf-8" | Out-Null
        }
    }
}
