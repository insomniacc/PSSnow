function ConvertTo-BatchRequest {
    param(
        [Parameter()]
        [string]
        #An absolute or instance relative URI
        $URI,
        [Parameter()]
        [string]
        [ValidateSet('POST','PATCH','PUT','DELETE')]
        $Method,
        [Parameter()]
        [object]
        #A string (sent as UTF-8) or a byte array (e.g file content)
        $Body,
        [Parameter()]
        [string]
        $ContentType = 'application/json',
        [Parameter()]
        [Switch]
        $ExcludeResponseHeaders
    )

    #? The batch API expects the URL relative to the instance, e.g /api/now/v2/table/incident
    $RelativeURL = if($URI -match '^https?://[^/]+(/.*)$'){ $Matches[1] }else{ "/$($URI.TrimStart('/'))" }

    $BatchRequest = @{
        id                       = (New-Guid).Guid
        url                      = $RelativeURL
        method                   = $Method
        headers                  = @(
                                        @{
                                            'name'  = 'Content-Type'
                                            'value' = $ContentType
                                        },
                                        @{
                                            'name'  = 'Accept'
                                            'value' = 'application/json'
                                        }
                                    )
        exclude_response_headers = $ExcludeResponseHeaders.IsPresent
        #? $null rather than an empty $() result, which PS 5.1 serialises as {} and ServiceNow rejects the whole batch
        body                     = $null
    }
    if($Body -is [byte[]]){
        $BatchRequest.body = [Convert]::ToBase64String($Body)
    }elseif($Body){
        $BatchRequest.body = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Body))
    }
    return $BatchRequest
}
