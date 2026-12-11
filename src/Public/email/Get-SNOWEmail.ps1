function Get-SNOWEmail {
    <#
    .SYNOPSIS
        Retrieves an email from ServiceNow
    .DESCRIPTION
        Returns the details of an email (recipients, subject, body, state etc.) using the Email API.
        To search emails, use Get-SNOWObject -Table sys_email.
    .OUTPUTS
        PSCustomObject. The email details.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWEmail
    .LINK
        https://docs.servicenow.com/csh?topicname=email-api.html&version=latest
    .EXAMPLE
        Send-SNOWEmail -To "user@example.com" -Subject "Test" -Body "Test" -PassThru | Get-SNOWEmail
        Sends an email and returns its details, including its state
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('id','SysID')]
        [string]
        #The sys_id of the email
        $Sys_ID,
        [Parameter()]
        [string[]]
        #Fields to return
        $Fields
    )
    Process {
        $URI = ConvertTo-QueryString -BaseURL "api/now/v1/email/$Sys_ID" -QueryParameters @{ sysparm_fields = $Fields -join ',' }
        $Response = Invoke-SNOWWebRequest -UseRestMethod -Method GET -URI $URI
        if($Response){
            return $Response.result
        }
    }
}
