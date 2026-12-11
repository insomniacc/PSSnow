function Get-SNOWAttachment {
    <#
    .SYNOPSIS
        Gets attachments from servicenow.
    .DESCRIPTION
        Retrieves attachment records or binary data from either a direct lookup, parent object or query.
    .NOTES
        System limitations on uploaded files, such as maximum file size and allowed attachment types are configured within ServiceNow. Default max file size is 1024MB.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWAttachment
    .LINK
        https://docs.servicenow.com/csh?topicname=c_AttachmentAPI.html&version=latest
    .EXAMPLE
        Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304
        Provide the sys_id of an attachment to look it up directly
    .EXAMPLE
        Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru
        Downloads and returns the attachment content in the 'content' property. Text, JSON and XML files are returned as text, anything else as a byte array.
    .EXAMPLE
        $Attachment = Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru
        [System.IO.File]::WriteAllBytes("C:\temp\$($Attachment.file_name)", $Attachment.content)
        Saves binary content returned with -PassThru
    .EXAMPLE
        Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru -OutputDestination "c:\temp"
        Downloads and saves the attachment into the specified destination folder with the original filename
    .EXAMPLE
        Get-SNOWAttachment -Sys_ID a73f6d2447292110d3e5fa8bd36d4304 -PassThru -OutputDestination "c:\temp" -OutputFilename "NewFilename.jpg"
        Downloads and saves the attachment into the specified destination with a different filename.
    .EXAMPLE
        Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWAttachment -PassThru -OutputDestination "c:\temp"
        Pipe any Get-SNOW* table command to get all the associated attachments and save them into the output destination
    .EXAMPLE
        Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWAttachment
        Pipe any Get-SNOW* table command to get all the associated attachment records
    #>

    [CmdletBinding(SupportsShouldProcess,ConfirmImpact="High")]
    param (
        [Parameter(ParameterSetName='Attachment', Mandatory)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [string]
        #The sys_id of an attachment record
        $Sys_ID,
        [Parameter(ValueFromPipeline, ParameterSetName='SNOWObject', Mandatory)]
        [ValidateScript({ 
            if(($_ | Get-Member -MemberType NoteProperty).Name -contains 'sys_id'){
                $True
            }else{
                Throw 'SNOWObject does not contain a sys_id property'
            }
        })]
        [PSCustomObject]
        #Any record with a sys_id (e.g from a Get-SNOW* command). Returns its attachments, or the attachment itself if an attachment record is piped
        $SNOWObject,
        [Parameter(ParameterSetName='Query',Mandatory)]
        [string]
        #Can be copied directly from the snow web gui
        $Query,
        [Parameter(ParameterSetName='Query')]
        [Parameter(ParameterSetName='SNOWObject')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Number of records to skip
        $Offset,
        [Parameter(ParameterSetName='Query')]
        [Parameter(ParameterSetName='SNOWObject')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]
        #Maximum number of attachment records to return
        $Limit,
        [Parameter(ParameterSetName='Attachment')]
        [Parameter(ParameterSetName='SNOWObject')]
        [Parameter(ParameterSetName='Query')]
        [switch]
        #Downloads the attachment content. Text, JSON and XML content is returned as text, anything else as a byte array
        $PassThru,
        [Parameter(ParameterSetName='Attachment')]
        [Parameter(ParameterSetName='SNOWObject')]
        [Parameter(ParameterSetName='Query')]
        [string]
        #Folder to save attachments to (implies -PassThru)
        $OutputDestination,
        [Parameter(ParameterSetName='Attachment')]
        [Parameter(ParameterSetName='SNOWObject')]
        [Parameter(ParameterSetName='Query')]
        [string]
        #File name to save the attachment as (defaults to the original file name)
        $OutputFilename,
        [Parameter(ParameterSetName='Attachment')]
        [Parameter(ParameterSetName='SNOWObject')]
        [Parameter(ParameterSetName='Query')]
        [switch]
        #Creates the destination folder if needed and overwrites existing files without prompting
        $Force,
        [Parameter(ParameterSetName='Query')]
        [Parameter(ParameterSetName='SNOWObject')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]
        #Records per page when paginating
        $PaginationAmount = 50,
        [Parameter(ParameterSetName='Attachment')]
        [Parameter(ParameterSetName='SNOWObject')]
        [Parameter(ParameterSetName='Query')]
        [switch]
        #Matches attachments on the parent sys_id only, ignoring the table name of the piped object
        $DisregardSourceTable
    )
    
    begin {
        $BaseURL = "api/now/v1/attachment"      
        $EnablePagination = $True
        
        if($OutputDestination -and -not $PassThru.IsPresent){
            $PassThru = [switch]$True
        }
    }
    
    process {
        $LookupType = if($PSCmdlet.ParameterSetName -eq 'SNOWObject'){
            <#
                A little unorthodox but I wanted an approach that lets a user pipe any servicenow object into this command to either get the associated attachments from a parent object OR if the object itself is an attachment, then the attachment record.
                This is done by taking the common keys from sys_attachment (not download_link because this doesn't show when viewing from the table API), and comparing to the keys on the input object
                If everything matches (not caring about any custom added fields) then it can be said this is an attachment, otherwise the sys_id will be used to lookup the parent.
            #>
            $Sys_ID = $SNOWObject.sys_id
            $SNOWObjectKeys = ($SNOWObject | Get-Member -MemberType NoteProperty).Name
            $Sys_AttachmentKeys = @(
                'size_bytes'
                'file_name'
                'table_name'
                'sys_id'
                'content_type'
                'size_compressed'
                'table_sys_id'
                'hash'
            )
            
            $ObjectTypeValidator = $Sys_AttachmentKeys.ForEach({$_ -in $SNOWObjectKeys})
            if($ObjectTypeValidator -NotContains $False ){
                'Attachment'
            }else{
                'Parent'
            }
        }else{
            $PSCmdlet.ParameterSetName
        }
        
        switch($LookupType){
            'Attachment'    {
                $URI = "$BaseURL/$Sys_ID"
                $EnablePagination = $False
            }
            'Parent'        {
                $AttachmentQuery = "table_sys_id=$Sys_ID"
                if(-not $DisregardSourceTable.IsPresent){
                    $AttachmentQuery += "^table_name=$($SNOWObject.sys_class_name)"
                }
                $URI = "$BaseURL`?sysparm_query=$([System.Uri]::EscapeDataString($AttachmentQuery))"
            }
            'Query'         {$URI = "$BaseURL`?sysparm_query=$([System.Uri]::EscapeDataString($Query))"}
        }     
        
        #? A limit within the page size is still paginated: SNOW removes records the user cannot read after applying the limit, so a single page can return fewer records than asked for
        if($Limit -and $Limit -le $PaginationAmount){
            $PaginationAmount = $Limit
        }
    
        if($Offset){
            $EnablePagination = $False
            $URI              = "$URI&sysparm_offset=$Offset"
        }
        
        if($LookupType -ne 'Attachment'){
            #? Always apply the limit (Default pagination or user defined)
            $URI = "$URI&sysparm_limit=$PaginationAmount"   
        }


        #? Failures are written by Invoke-SNOWWebRequest (not caught and re-written, which would duplicate them in -ErrorVariable)
        $WebError = $null
        $Attachments = [System.Collections.ArrayList]@()
        $Attachments =  if($EnablePagination){
                                $Offset = 0
                                Do{
                                    $Response = Invoke-SNOWWebRequest -URI "$URI&sysparm_offset=$Offset" -Method GET -ErrorVariable WebError
                                    if($WebError){ return }
                                    $Page = @(($Response.Content | ConvertFrom-Json).Result)
                                    if($Page.Count -gt 0){
                                        $Attachments.AddRange($Page)
                                    }
                                    $Offset += $PaginationAmount
                                    #? Stop when there is no next link, the offset passes X-Total-Count or the limit has been reached
                                    $TotalCount = 0
                                    [void][int]::TryParse("$($Response.Headers.'X-Total-Count')", [ref]$TotalCount)
                                    $MorePages = "$($Response.Headers.Link)" -like '*rel="next"*' -and
                                                 ($TotalCount -eq 0 -or $Offset -lt $TotalCount) -and
                                                 (-not $Limit -or $Attachments.Count -lt $Limit)
                                }While($MorePages)
                                #? Array slice rather than Select-Object -First, which adds a StopUpstreamCommandsException to -ErrorVariable on PS 5.1
                                if($Limit -and $Attachments.Count -gt $Limit){
                                    @($Attachments[0..($Limit - 1)])
                                }else{
                                    @($Attachments)
                                }
                            }else{
                                #? If this is a direct 'attachment' lookup, we already have the full attachment object, and PassThru is specified then we don't need to get the record again.
                                if(-not ($PSCmdlet.ParameterSetName -eq 'SNOWObject' -and $LookupType -eq 'Attachment' -and $PassThru.IsPresent)){
                                    (Invoke-SNOWWebRequest -UseRestMethod -URI $URI -Method GET -ErrorVariable WebError).Result
                                }else{
                                    $SNOWObject
                                }
                            }
        if($WebError){
            Return
        }

        if($PassThru.IsPresent){
            #? Show progress for file downloads
            $ProgressPreference = "Continue"
            $Attachments = Foreach($Attachment in $Attachments){
                if(-not $OutputDestination){
                    $OutputDestination = $PWD
                }
                #? Download through the URL given to Set-SNOWAuth, download_link uses the instance host name which may differ (e.g custom domains)
                $DownloadURI = "api/now/v1/attachment/$($Attachment.sys_id)/file"
                $OutFilepath = if($OutputFilename){
                    Join-Path -Path $OutputDestination -ChildPath $OutputFilename
                }else{
                    Join-Path -Path $OutputDestination -ChildPath $Attachment.file_name
                }

                if($Force.IsPresent){
                    [void](New-Item $OutputDestination -Force -ItemType "Directory" -Verbose:$False)
                }

                if($PSBoundParameters.OutputDestination -or $PSBoundParameters.OutputFilename){                    
                    #? Skip existing files unless -Force is used or the overwrite is confirmed
                    if(-not $Force.IsPresent -and (Test-Path $OutFilepath) -and -not $PSCmdlet.ShouldProcess($OutFilepath,'Overwrite existing file')){
                        continue
                    }
                    Invoke-SNOWWebRequest -UseRestMethod -URI $DownloadURI -OutFile $OutFilepath -Method GET -ErrorVariable WebError
                    if($WebError){
                        continue
                    }
                    $Attachment | Add-Member -MemberType NoteProperty -Name 'output_filepath' -Value $OutFilepath -Force
                    $Attachment
                }else{
                    #? Text content is returned as is, anything else as a byte array (Invoke-RestMethod decodes binary data as text which corrupts it)
                    if($Attachment.content_type -match '^text/|json|xml'){
                        $Content = Invoke-SNOWWebRequest -UseRestMethod -URI $DownloadURI -Method GET -ErrorVariable WebError
                    }else{
                        $Content = (Invoke-SNOWWebRequest -URI $DownloadURI -Method GET -ErrorVariable WebError).RawContentStream
                        if($Content){ $Content = $Content.ToArray() }
                    }
                    if($WebError){
                        continue
                    }
                    $Attachment | Add-Member -MemberType NoteProperty -Name 'content' -Value $Content -Force
                    $Attachment
                }
            }
        }
        
        Return $Attachments
    }
}