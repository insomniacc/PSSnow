function Invoke-SNOWSCRecordProducer {
    <#
    .SYNOPSIS
        Submits a record producer
    .DESCRIPTION
        Submits a record producer with the supplied variables, creating the record defined by the producer (e.g an incident).
    .OUTPUTS
        PSCustomObject. The created record's number, sys_id and table (-PassThru only).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWSCRecordProducer
    .LINK
        https://docs.servicenow.com/csh?topicname=c_ServiceCatalogAPI.html&version=latest
    .EXAMPLE
        Invoke-SNOWSCRecordProducer -Sys_ID "3f1dd0320a0a0b99000a53f7604a2ef9" -Properties @{urgency="2";comments="Printer offline"} -PassThru
        Submits the record producer and returns the created record details
    .NOTES
        While using this function it is possible to bypass any validation that may be present on the web form.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('SysID')]
        [string]
        # The sys_id of the record producer
        $Sys_ID,
        [Parameter()]
        [hashtable]
        # Record producer variables (name/value pairs)
        $Properties,
        [Parameter()]
        [ValidateSet("desktop","mobile","both")]
        [string]
        #UI view for which to render the data
        $View,
        [Parameter()]
        [switch]
        #Returns the created record details
        $PassThru
    )
    Begin {
        $BaseURL = "api/sn_sc/servicecatalog/items"
        $Headers = @{
            'Accept' = 'application/json'
        }
        #Charset is required for 5.1 to send non ASCII characters correctly
        $ContentType = 'application/json;charset=utf-8'
    }
    Process {
        $URI = ConvertTo-QueryString -BaseURL "$BaseURL/$Sys_ID/submit_producer" -QueryParameters @{sysparm_view = $View}
        $Body = @{ variables = $Properties } | ConvertTo-Json -Compress -Depth 10

        if($PSCmdlet.ShouldProcess($URI,'POST')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -Headers $Headers -ContentType $ContentType -URI $URI -Body $Body
            if($Response -and $PassThru.IsPresent){
                return $Response.result
            }
        }
    }
}
