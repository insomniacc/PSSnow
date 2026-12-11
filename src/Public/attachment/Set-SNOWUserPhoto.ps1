function Set-SNOWUserPhoto {
    <#
    .SYNOPSIS
        Attaches a picture to a user record and updates the photo property
    .DESCRIPTION
        This function uses the Attachment API to upload a photo to a user record as a hidden attachment
    .OUTPUTS
        PSCustomObject. The full table record (requires -PassThru).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWUserPhoto
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        $User | Set-SNOWUserPhoto -filepath "C:\Temp\Bruce.jpg"
        Updates a user photo
    #> 

    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter(ParameterSetName = 'Filepath', Mandatory)]
        [ValidateScript({
            if($_ | Test-Path){
                if($_ | Test-Path -PathType Leaf){
                    $filetypes = @('.jpg','.png','.bmp','.gif','.jpeg','.ico','.svg')
                    if([System.IO.Path]::GetExtension($_) -in $filetypes){
                        $true
                    }else{
                        Throw "Incorrect filetype, must be one of the following: $($filetypes -join ',')"
                    }
                }else{
                    Throw "Filepath cannot be a directory."
                }
            }else{
                Throw "Unable to find file."
            }
        })]
        [System.IO.FileInfo]
        #Path to the image file
        $Filepath,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [alias('SysID')]
        [ValidateScript({
            if($_ -match "^[0-9a-f]{32}$"){
                $true
            }else{
                Throw "Must be a valid sys_id"
            }
        })]
        [string]
        #The sys_id of the user record in the sys_user table
        $Sys_ID,
        [Parameter()]
        [switch]
        #Returns the new attachment record
        $PassThru,
        [Parameter(DontShow)]
        [switch]
        #Returns the request for Invoke-SNOWBatch instead of making the call
        $AsBatchRequest
    )
    
    process {
        $BatchRequest = $AsBatchRequest.IsPresent -or $script:SNOWBatchMode

        if($BatchRequest -or $PSCmdlet.ShouldProcess($Sys_ID,"SET")){
            #? Replace any existing user photo (only once the change has been confirmed)
            if(-not $BatchRequest){
                #? Stop if the existing photo cannot be removed (e.g no delete access), otherwise the user would end up with two photos
                #? The error itself is written by the inner call, a warning adds the context without a second error in -ErrorVariable
                $ExistingPhotos = Get-SNOWAttachment -Query "table_sys_id=$Sys_ID^file_name=photo^table_name=ZZ_YYsys_user" -ErrorVariable PhotoError
                Foreach($Photo in $ExistingPhotos){
                    if(-not $PhotoError){
                        $Photo | Remove-SNOWAttachment -Confirm:$false -ErrorVariable PhotoError
                    }
                }
                if($PhotoError){
                    Write-Warning "Unable to replace the existing photo for user $Sys_ID, the new photo was not uploaded."
                    return
                }
            }

            $AttachmentSplat = @{
                File = $Filepath
                Sys_ID = $Sys_ID
                Sys_Class_Name = "ZZ_YYsys_user"
                PassThru = $PassThru.IsPresent
                AttachedFilename = "photo"
                AsBatchRequest = $AsBatchRequest.IsPresent
            }
            New-SNOWAttachment @AttachmentSplat
        }
    }
}