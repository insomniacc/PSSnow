function Send-SNOWEmail {
    <#
    .SYNOPSIS
        Sends an email from ServiceNow
    .DESCRIPTION
        Sends an email using the Email API, optionally associated with a record (e.g an incident), in which case it is shown in the record's activity.
        Requires the email_api_send role.
    .OUTPUTS
        PSCustomObject. The created email id and links (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Send-SNOWEmail
    .LINK
        https://docs.servicenow.com/csh?topicname=email-api.html&version=latest
    .EXAMPLE
        Send-SNOWEmail -To "bruce.wayne@example.com" -Subject "Maintenance tonight" -Body "Servers will be patched at 22:00"
        Sends a plain text email
    .EXAMPLE
        Get-SNOWIncident -number "INC0010001" | Send-SNOWEmail -To "User One <user1@example.com>" -Cc "team@example.com" -Subject "Update" -Body "<b>Resolved</b>" -BodyAsHtml
        Sends an HTML email associated with the incident
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [string[]]
        #Recipient addresses, e.g "user@example.com" or "User One <user@example.com>"
        $To,
        [Parameter()]
        [string[]]
        #Copied recipient addresses
        $Cc,
        [Parameter()]
        [string[]]
        #Blind copied recipient addresses
        $Bcc,
        [Parameter(Mandatory)]
        [string]
        #The email subject
        $Subject,
        [Parameter()]
        [string]
        #The email body
        $Body,
        [Parameter()]
        [switch]
        #Sends the body as HTML
        $BodyAsHtml,
        [Parameter(ValueFromPipelineByPropertyName)]
        [alias('sys_class_name','table_name')]
        [string]
        #The table of the record to associate the email with (e.g incident)
        $Table,
        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('table_record_id','SysID')]
        [string]
        #The sys_id of the record to associate the email with
        $Sys_ID,
        [Parameter()]
        [hashtable]
        #Additional email headers
        $Headers,
        [Parameter()]
        [ValidateSet('low','normal','high')]
        [string]
        #The importance of the email (other values are rejected by ServiceNow)
        $Importance,
        [Parameter()]
        [switch]
        #Returns the created email
        $PassThru
    )
    Process {
        if(($Table -and -not $Sys_ID) -or ($Sys_ID -and -not $Table)){
            Throw "-Table and -Sys_ID must be used together to associate the email with a record"
        }

        $EmailBody = [ordered]@{
            to      = @($To)
            subject = $Subject
        }
        #? Assigned directly, as the output of an if statement unwraps a single address into a string, which ServiceNow rejects (it requires an array)
        if($Cc){ $EmailBody.cc = @($Cc) }
        if($Bcc){ $EmailBody.bcc = @($Bcc) }
        $Optional = [ordered]@{
            html            = $(if($BodyAsHtml.IsPresent){ $Body })
            text            = $(if(-not $BodyAsHtml.IsPresent){ $Body })
            table_name      = $Table
            table_record_id = $Sys_ID
            headers         = $Headers
            importance      = $Importance
        }
        foreach($Property in $Optional.GetEnumerator()){
            if($Property.Value){
                $EmailBody[$Property.Key] = $Property.Value
            }
        }

        if($PSCmdlet.ShouldProcess(($To -join ', '), "Send email '$Subject'")){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI "api/now/v1/email" -Body ($EmailBody | ConvertTo-Json -Depth 5 -Compress) -ContentType "application/json;charset=utf-8"
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
