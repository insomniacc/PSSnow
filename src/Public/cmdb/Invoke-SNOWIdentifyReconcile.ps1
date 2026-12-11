function Invoke-SNOWIdentifyReconcile {
    <#
    .SYNOPSIS
        Inserts or updates CIs using the Identification and Reconciliation engine (IRE)
    .DESCRIPTION
        Sends a payload of CIs (and optionally relations) to the Identification and Reconciliation API, which applies identification and reconciliation rules to avoid duplicate CIs and only accept data from authorized sources.
        -Simulate returns the operations that would be performed (insert/update) without committing any changes.
        Any of the enhanced options (-PartialPayloads, -PartialCommits, -DeduplicatePayloads, -GenerateSummary) use the enhanced endpoint.
    .OUTPUTS
        PSCustomObject. The result for each item (className, operation, sysId, errors...) and relation.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Invoke-SNOWIdentifyReconcile
    .LINK
        https://docs.servicenow.com/csh?topicname=c_IdentifyReconcileAPI.html&version=latest
    .EXAMPLE
        $Items = @(
            @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123"; ram = "16384" } }
        )
        Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Simulate
        Shows whether the server would be inserted or updated, without committing any changes
    .EXAMPLE
        $Items = @(
            @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123" } }
            @{ className = "cmdb_ci_app_server_tomcat"; values = @{ name = "tomcat@lnx01"; install_directory = "/opt/tomcat"; tcp_port = "8080" } }
        )
        $Relations = @( @{ parent = 1; child = 0; type = "Runs on::Runs" } )
        (Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Relations $Relations).items | Select-Object className, operation, sysId
        Inserts or updates a server and the application server that runs on it
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [string]
        #Source of the data, must be a valid choice for the discovery_source field (e.g ServiceNow). Payloads without a valid source are stored as incomplete payloads.
        $DataSource,
        [Parameter(Mandatory)]
        [ValidateCount(1, [int]::MaxValue)]
        [hashtable[]]
        #The CIs, each with a className and values (and optionally internal_id, lookup, related, sys_object_source_info, settings)
        $Items,
        [Parameter()]
        [hashtable[]]
        #Relations between items, each with parent/child (item indexes) or parent_id/child_id (internal_ids) and a type (cmdb_rel_type name, e.g Runs on::Runs)
        $Relations,
        [Parameter()]
        [hashtable[]]
        #Reference fields between items, each with referenced, referencedBy (internal_ids) and referenceField
        $ReferenceItems,
        [Parameter()]
        [switch]
        #Returns the operations that would be performed without committing any changes
        $Simulate,
        [Parameter()]
        [switch]
        #Enhanced option: allows payloads that do not meet identification rules to be stored as partial payloads
        $PartialPayloads,
        [Parameter()]
        [switch]
        #Enhanced option: commits the items that can be processed even if others in the payload fail
        $PartialCommits,
        [Parameter()]
        [switch]
        #Enhanced option: removes duplicate items within the payload
        $DeduplicatePayloads,
        [Parameter()]
        [switch]
        #Enhanced option: adds a summary of the operations performed per class
        $GenerateSummary
    )
    Process {
        $Options = [ordered]@{
            partial_payloads     = $PartialPayloads.IsPresent
            partial_commits      = $PartialCommits.IsPresent
            deduplicate_payloads = $DeduplicatePayloads.IsPresent
            generate_summary     = $GenerateSummary.IsPresent
        }
        $Enhanced = $Options.Values -contains $true

        $BaseURL = switch($true){
            ($Simulate.IsPresent -and $Enhanced) { 'api/now/identifyreconcile/queryEnhanced'; break }
            ($Simulate.IsPresent)                { 'api/now/identifyreconcile/query'; break }
            ($Enhanced)                          { 'api/now/identifyreconcile/enhanced'; break }
            default                              { 'api/now/identifyreconcile' }
        }
        $QueryParameters = [ordered]@{ sysparm_data_source = $DataSource }
        if($Enhanced){
            $QueryParameters.options = ($Options.GetEnumerator() | ForEach-Object { "$($_.Key):$($_.Value.ToString().ToLower())" }) -join ','
        }
        $URI = ConvertTo-QueryString -BaseURL $BaseURL -QueryParameters $QueryParameters

        $Body = @{ items = $Items }
        if($Relations){
            $Body.relations = $Relations
        }
        if($ReferenceItems){
            $Body.referenceItems = $ReferenceItems
        }
        $Body = $Body | ConvertTo-Json -Depth 10 -Compress

        if($Simulate.IsPresent -or $PSCmdlet.ShouldProcess("$($Items.Count) item(s) from $DataSource",'Identify and reconcile')){
            $Response = Invoke-SNOWWebRequest -UseRestMethod -Method POST -URI $URI -Body $Body -ContentType "application/json;charset=utf-8"
            if($Response){
                $Response.result
            }
        }
    }
}
