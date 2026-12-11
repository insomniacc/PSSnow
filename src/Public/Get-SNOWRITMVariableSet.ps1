function Get-SNOWRITMVariableSet {
    <#
    .SYNOPSIS
        Gets all associated variables for a RITM
    .DESCRIPTION
        Returns all the RITM variables and display labels
    .EXAMPLE
        Get-SNOWRITMVariableSet -number "RITM0010001"
        Returns RITM Variables for RITM0010001
    .EXAMPLE
        Get-SNOWRITMVariableSet -Sys_id a07e6bd947616110d3e5fa8bd36d4339
        Returns RITM Variables for the RITM with a sys_id of a07e6bd947616110d3e5fa8bd36d4339
    .EXAMPLE
        Get-SNOWRITMVariableSet -number "RITM0010001" -IncludeLabels
        Returns RITM Variables for RITM0010001, adding the display label to the output object
    .EXAMPLE
        Get-SNOWSCRequestedItem -Number "RITM0010001" | Get-SNOWRITMVariableSet
        Returns RITM Variables for RITM0010001
    .EXAMPLE
        (Get-SNOWRITMVariableSet -number "RITM0010001" -IncludeMultiRow).server_list | Format-Table
        Returns the rows of the multi-row variable set 'server_list' (one object per row)
    .NOTES
        Variable names are not unique across variable sets, if a name is repeated the duplicates are suffixed (e.g name_2).
    .LINK
        https://github.com/insomniacc/PSSnow/wiki/Get-SNOWRITMVariableSet
    #>

    [CmdletBinding(DefaultParameterSetName='sys_id')]
    [alias('Get-SNOWSCRequestedItemVariableSet')]
    [alias('Get-SNOWSCRequestedItemVariable')]
    param (
        [Parameter(Mandatory, ValueFromPipelineByPropertyName, ParameterSetName='number')]
        [string]
        #The RITM number, e.g RITM0010001
        $Number,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName, ParameterSetName='sys_id')]
        [ValidateScript({ $_ | Confirm-SysID -ValidateScript })]
        [alias('sysid')]
        [string]
        #The sys_id of the RITM
        $Sys_Id,
        [Parameter(ParameterSetName='sys_id')]
        [Parameter(ParameterSetName='number')]
        [switch]
        #Each variable is returned as an object with a label and value
        $IncludeLabels,
        [Parameter(ParameterSetName='sys_id')]
        [Parameter(ParameterSetName='number')]
        [switch]
        #Includes multi-row variable sets, each is returned as an array of row objects (requires an additional call)
        $IncludeMultiRow
    )
    begin {
        $table = "sc_item_option_mtom"
    }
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
        
        $MTOMSplat = @{
            Table  = $table
            Query  = "request_item=$RitmID"
            Fields =    @( 
                            "sc_item_option.item_option_new.name",
                            "sc_item_option.item_option_new",
                            "sc_item_option.value"
                        ) 
            ExcludeReferenceLinks = $true
            DisplayValue          = $true
        }
        $RITMVariables = Get-SNOWObject @MTOMSplat
        if($IncludeMultiRow.IsPresent){
            $MultiRowSplat = @{
                Table  = "sc_multi_row_question_answer"
                Query  = "parent_id=$RitmID^ORDERBYrow_index"
                Fields = @("variable_set.internal_name", "row_index", "item_option_new.name", "value")
                ExcludeReferenceLinks = $true
                DisplayValue          = $true
            }
            $MultiRowAnswers = Get-SNOWObject @MultiRowSplat
        }

        if($RITMVariables -or $MultiRowAnswers){
            $OutputObject = [PSCustomObject]@{}
            switch ($PSCmdlet.ParameterSetName) {
                "number" {
                    $OutputObject | Add-Member -MemberType NoteProperty -Name "number" -Value $number
                }
                "sys_id" {
                    $OutputObject | Add-Member -MemberType NoteProperty -Name "sys_id" -Value $sys_id
                }
            }

            $Variables = @(foreach($RITMVariable in $RITMVariables){
                $Value = if($IncludeLabels.IsPresent){
                    [PSCustomObject]@{
                        label = $RITMVariable."sc_item_option.item_option_new"
                        value = $RITMVariable."sc_item_option.value"
                    }
                }else{
                    $RITMVariable."sc_item_option.value"
                }
                @{ Name = $RITMVariable."sc_item_option.item_option_new.name"; Value = $Value }
            })

            #? Multi-row variable sets, one object per row (grouped by row_index)
            $Variables += @(foreach($VariableSet in ($MultiRowAnswers | Group-Object {$_.'variable_set.internal_name'})){
                $Rows = foreach($Row in ($VariableSet.Group | Group-Object {$_.row_index})){
                    $RowObject = [ordered]@{}
                    foreach($Answer in $Row.Group){
                        $RowObject[$Answer.'item_option_new.name'] = $Answer.value
                    }
                    [PSCustomObject]$RowObject
                }
                @{ Name = $VariableSet.Name; Value = @($Rows) }
            })

            foreach($Variable in $Variables){
                #Variables without a name (e.g labels/containers) are skipped
                if(-not $Variable.Name){ continue }

                #? Variable names are not unique across variable sets, duplicates are suffixed rather than overwritten
                $PropertyName = $Variable.Name
                $Suffix = 1
                while($OutputObject.PSObject.Properties[$PropertyName]){
                    $Suffix++
                    $PropertyName = "$($Variable.Name)_$Suffix"
                }
                if($Suffix -gt 1){
                    Write-Warning "Variable name '$($Variable.Name)' is used more than once, returned as '$PropertyName'"
                }
                $OutputObject | Add-Member -MemberType NoteProperty -Name $PropertyName -Value $Variable.Value
            }

            return $OutputObject
        }
    }
}
