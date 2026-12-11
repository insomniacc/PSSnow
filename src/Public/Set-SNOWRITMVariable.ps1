function Set-SNOWRITMVariable {
    <#
    .SYNOPSIS
        Set the value of a variable associated with a RITM
    .DESCRIPTION
        Updates the value of a variable in the sc_item_option table.
        A multi-row variable set is updated by its name (the variable set's internal name), -Value then takes all of its rows and replaces the existing rows in the sc_multi_row_question_answer table.
        The columns of a multi-row variable set cannot be set on their own, set the whole variable set instead.
    .EXAMPLE
        Set-SNOWRITMVariable -Sys_id "a07e6bd947616110d3e5fa8bd36d4339" -Name "business_purpose" -Value "Hello World"
        Sets the value of business_purpose on a RITM with the sys_id of 'a07e6bd947616110d3e5fa8bd36d4339' to 'Hello World'
    .EXAMPLE
        Set-SNOWRITMVariable -Number "RITM0010001" -Name "business_purpose" -Value "Hello World"
        Sets the value of business_purpose on RITM00100001 to 'Hello World'
    .EXAMPLE
        Get-SNOWSCRequestedItem -number "RITM00100001" | Set-SNOWRITMVariable -Name "business_purpose" -Value "Hello World"
        Sets the value of business_purpose on RITM00100001 to 'Hello World'
    .EXAMPLE
        $Rows = @(
            @{ device_type = "iphone"; storage = "256"; quantity = "2" }
            @{ device_type = "android"; storage = "64"; quantity = "1" }
        )
        Set-SNOWRITMVariable -Number "RITM0010001" -Name "mobile_devices_set" -Value $Rows
        Replaces the rows of the multi-row variable set 'mobile_devices_set' on RITM0010001 with two rows. Columns that are left out of a row are set to an empty value.
    .EXAMPLE
        $Rows = (Get-SNOWRITMVariableSet -Number "RITM0010001" -IncludeMultiRow).mobile_devices_set
        $Rows[0].quantity = "5"
        Set-SNOWRITMVariable -Number "RITM0010001" -Name "mobile_devices_set" -Value $Rows
        Changes the quantity in the first row of a multi-row variable set, keeping the other rows. The rows can also be given as JSON, e.g -Value '[{"device_type":"iphone","quantity":"2"}]'
    .NOTES
        Multi-row variable set values are stored as text, as they would be by the catalog: reference columns take a sys_id and checkboxes take true or false.
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Set-SNOWRITMVariable
    #>

    [CmdletBinding(DefaultParameterSetName='sys_id', SupportsShouldProcess)]
    [alias('Set-SNOWSCRequestedItemVariable')]
    param (
        [Parameter(Mandatory, ValueFromPipelineByPropertyName, ParameterSetName='sys_id')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('sysid')]
        [string]
        #The sys_id of the RITM
        $Sys_Id,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName, ParameterSetName='number')]
        [string]
        #The RITM number, e.g RITM0010001
        $Number,
        [Parameter(Mandatory, ParameterSetName='sys_id')]
        [Parameter(Mandatory, ParameterSetName='number')]
        [string]
        #The variable name, or the internal name of a multi-row variable set
        $Name,
        [Parameter(Mandatory, ParameterSetName='sys_id')]
        [Parameter(Mandatory, ParameterSetName='number')]
        [AllowEmptyString()]
        [AllowEmptyCollection()]
        [object]
        #The new value. For a multi-row variable set: all of its rows, as hashtables, objects (e.g from Get-SNOWRITMVariableSet -IncludeMultiRow) or a JSON array. An empty array removes all rows.
        $Value
    )
    begin {}
    process {
        switch ($PSCmdlet.ParameterSetName) {
            "number" {
                $RITM = Get-SNOWSCRequestedItem -number $Number -Fields @('sys_id')
                if($null -eq $RITM){
                    Write-Error "Unable to locate $Number"
                    return
                }
                $RitmID = $RITM.sys_id
            }
            "sys_id" {
                $RitmID = $sys_id
            }
        }

        #? Variables are linked to the RITM through sc_item_option_mtom. Multi-row variable sets also have an (empty) variable per column there, their values are stored in sc_multi_row_question_answer.
        $MTOMSplat = @{
            Table  = "sc_item_option_mtom"
            Query  = "request_item=$RitmID^sc_item_option.item_option_new.name=$Name^ORsc_item_option.item_option_new.variable_set.internal_name=$Name"
            Fields = @(
                "sc_item_option",
                "sc_item_option.item_option_new",
                "sc_item_option.item_option_new.name",
                "sc_item_option.item_option_new.variable_set",
                "sc_item_option.item_option_new.variable_set.internal_name",
                "sc_item_option.item_option_new.variable_set.type"
            )
            ExcludeReferenceLinks = $true
        }
        $MTOMRecords = @(Get-SNOWObject @MTOMSplat)
        $Variable = @($MTOMRecords | Where-Object { $_.'sc_item_option.item_option_new.name' -eq $Name -and $_.'sc_item_option.item_option_new.variable_set.type' -ne 'one_to_many' })[0]
        $Columns = @($MTOMRecords | Where-Object { $_.'sc_item_option.item_option_new.variable_set.internal_name' -eq $Name -and $_.'sc_item_option.item_option_new.variable_set.type' -eq 'one_to_many' })

        if($Variable){
            #? Update the variable's value in the sc_item_option table
            if($PSCmdlet.ShouldProcess("RITM: $RitmID \ Variable: $Name","UPDATE")){
                Set-SNOWObject -table "sc_item_option" -sys_id $Variable.sc_item_option -Properties @{value=[string]$Value}
            }
            return
        }

        if(-not $Columns){
            $MultiRowColumn = @($MTOMRecords | Where-Object { $_.'sc_item_option.item_option_new.name' -eq $Name })[0]
            if($MultiRowColumn){
                Write-Error -Message "'$Name' is a column of the multi-row variable set '$($MultiRowColumn.'sc_item_option.item_option_new.variable_set.internal_name')'. Set the variable set with all of its rows instead, e.g -Name $($MultiRowColumn.'sc_item_option.item_option_new.variable_set.internal_name') -Value `$Rows" -Category InvalidArgument -ErrorId 'SNOWMultiRowColumn'
            }else{
                Write-Error "Unable to locate variable '$Name'"
            }
            return
        }

        #? Multi-row variable set: the rows can be given as JSON (as ServiceNow stores them when ordering)
        $Rows = $Value
        if($Rows -is [string]){
            if(-not $Rows.Trim()){
                $Rows = @()
            }else{
                $Json = ConvertFrom-SNOWJson -Json $Rows
                if($Json.Failed){
                    Write-Error -Message "-Value for the multi-row variable set '$Name' must be rows (hashtables or objects) or a JSON array of rows: $($Json.Message)" -Category InvalidArgument -ErrorId 'SNOWMultiRowInvalidValue'
                    return
                }
                $Rows = $Json.Value
            }
        }

        $ColumnsByName = @{}
        foreach($Column in $Columns){
            $ColumnsByName[$Column.'sc_item_option.item_option_new.name'] = $Column
        }
        #? All rows are checked before anything is changed
        $NewRows = [System.Collections.ArrayList]@()
        foreach($Row in @($Rows | Where-Object { $null -ne $_ })){
            $Cells = @{}
            if($Row -is [System.Collections.IDictionary]){
                foreach($Key in $Row.Keys){ $Cells["$Key"] = $Row[$Key] }
            }elseif($Row -is [string] -or $Row.GetType().IsPrimitive){
                Write-Error -Message "-Value for the multi-row variable set '$Name' must be rows (hashtables or objects) or a JSON array of rows, '$Row' is not a row" -Category InvalidArgument -ErrorId 'SNOWMultiRowInvalidValue'
                return
            }else{
                foreach($Property in $Row.PSObject.Properties){ $Cells[$Property.Name] = $Property.Value }
            }
            $UnknownColumns = @($Cells.Keys | Where-Object { -not $ColumnsByName.ContainsKey($_) })
            if($UnknownColumns){
                Write-Error -Message "The multi-row variable set '$Name' has no column $(($UnknownColumns | ForEach-Object { "'$_'" }) -join ', '). Columns: $(($ColumnsByName.Keys | Sort-Object) -join ', ')" -Category InvalidArgument -ErrorId 'SNOWMultiRowUnknownColumn'
                return
            }
            [void]$NewRows.Add($Cells)
        }

        if(-not $PSCmdlet.ShouldProcess("RITM: $RitmID \ Multi-row variable set: $Name ($($NewRows.Count) row(s))","REPLACE ROWS")){
            return
        }

        $VariableSetID = $Columns[0].'sc_item_option.item_option_new.variable_set'
        $ExistingAnswers = @(Get-SNOWObject -Table "sc_multi_row_question_answer" -Query "parent_id=$RitmID^variable_set=$VariableSetID" -Fields @('sys_id') -ErrorVariable LookupError)
        if($LookupError){ return }

        #? New rows are added before the existing rows are removed, so a failure part way through leaves the existing rows in place
        #row_index is a number, rows are shown in row_index order
        $RowIndexBase = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() * 1000
        $Created = [System.Collections.ArrayList]@()
        for($RowNumber = 0; $RowNumber -lt $NewRows.Count; $RowNumber++){
            foreach($Column in $Columns){
                $CellValue = $NewRows[$RowNumber][$Column.'sc_item_option.item_option_new.name']
                $Answer = @{
                    parent_id         = $RitmID
                    parent_table_name = "sc_req_item"
                    variable_set      = $VariableSetID
                    item_option_new   = $Column.'sc_item_option.item_option_new'
                    sc_item_option    = $Column.sc_item_option
                    row_index         = "$($RowIndexBase + $RowNumber)"
                    value             = if($CellValue -is [bool]){ "$CellValue".ToLower() }else{ [string]$CellValue }
                }
                $NewAnswer = New-SNOWObject -Table "sc_multi_row_question_answer" -Properties $Answer -PassThru -ErrorVariable CreateError
                if($CreateError -or -not $NewAnswer){
                    #? Undo the rows added so far, the existing rows have not been changed
                    foreach($CreatedID in $Created){
                        Remove-SNOWObject -Table "sc_multi_row_question_answer" -Sys_ID $CreatedID -Confirm:$false
                    }
                    return
                }
                [void]$Created.Add($NewAnswer.sys_id)
            }
        }

        foreach($ExistingAnswer in $ExistingAnswers){
            Remove-SNOWObject -Table "sc_multi_row_question_answer" -Sys_ID $ExistingAnswer.sys_id -Confirm:$false
        }
    }
}
