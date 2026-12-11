[CmdletBinding(DefaultParameterSetName='Default')]
param(
    [switch]
    $Test,
    [switch]
    $Documentation,
    [switch]
    #Builds GitHub wiki pages from docs/ into ./wiki (published by the Wiki workflow when a pull request is merged into main, or on a push whose commit message contains [wiki])
    $Wiki,
    [switch]
    #Runs the end-to-end tests in tests/E2E against a live instance (see the PSSNOW_E2E_* environment variables in tests/E2E/PSSnow.E2E.Tests.ps1)
    $EndToEnd,
    [Parameter(ParameterSetName='Bump')]
    [ValidateSet('Major','Minor','Patch')]
    [string]
    $BumpVersion = "Patch",
    [Parameter(ParameterSetName='Specific')]
    [version]
    $SpecificVersion
)

$Scriptpath = $PSScriptRoot
$ModulePath = Join-Path $Scriptpath "src"
$ProjectName = "PSSnow"
#Import-Module "$ModulePath\$ProjectName.psd1" -Force -ErrorAction Stop

if($Test.IsPresent){
    Write-Host "Running PSScriptAnalyzer tests"
    $AnalyzerSettings = @{
        Severity = @('Error', 'Warning')
        Rules    = @{
            #The module must remain compatible with Windows PowerShell 5.1
            PSUseCompatibleSyntax = @{
                Enable         = $true
                TargetVersions = @('5.1', '7.0')
            }
        }
    }
    if(-not (Get-Command Invoke-ScriptAnalyzer -ErrorAction SilentlyContinue)){
        Throw "PSScriptAnalyzer is not installed. Please use 'Install-Module PSScriptAnalyzer'"
    }
    $AnalyzerResults = Invoke-ScriptAnalyzer -Path $ModulePath -Recurse -Settings $AnalyzerSettings
    if($AnalyzerResults){
        $AnalyzerResults | Format-Table -AutoSize -Wrap | Out-String -Width 200 | Write-Host
        Throw "ScriptAnalyzer found rules with Warning/Error that need to be addressed"
    }else{
        Write-Host "ScriptAnalyzer checks passed" -ForegroundColor Green
    }

    Write-Host "Running Pester tests"
    $MinimumVersion = [version]'6.3.0'
    try{
        Import-Module Pester -MinimumVersion $MinimumVersion -ErrorAction Stop
    }catch{
        Throw "Pester is not installed. Required minimum version: $MinimumVersion"
    }

    $PesterConfiguration = New-PesterConfiguration
    $PesterConfiguration.Run.Path = Join-Path $Scriptpath "tests"
    $PesterConfiguration.Run.PassThru = $true
    #? The end-to-end tests need a live instance, they are run with -EndToEnd
    $PesterConfiguration.Filter.ExcludeTag = 'E2E'
    $PesterConfiguration.Output.Verbosity = 'Normal'
    $PesterConfiguration.TestResult.Enabled = $true
    $PesterConfiguration.TestResult.OutputFormat = 'NUnitXml'
    $PesterConfiguration.TestResult.OutputPath = Join-Path $Scriptpath "TestResults.xml"

    $PesterResults = Invoke-Pester -Configuration $PesterConfiguration
    if($PesterResults.FailedCount -gt 0 -or $PesterResults.FailedContainersCount -gt 0){
        Throw "$($PesterResults.FailedCount) Pester tests and $($PesterResults.FailedContainersCount) test files failed"
    }
}

if($EndToEnd.IsPresent){
    if(-not $env:PSSNOW_E2E_INSTANCE){
        Throw "Set PSSNOW_E2E_INSTANCE (and PSSNOW_E2E_USERNAME/PSSNOW_E2E_PASSWORD and/or PSSNOW_E2E_CLIENTID/PSSNOW_E2E_CLIENTSECRET) to run the end-to-end tests"
    }
    Import-Module Pester -MinimumVersion '6.3.0' -ErrorAction Stop
    $PesterConfiguration = New-PesterConfiguration
    $PesterConfiguration.Run.Path = Join-Path $Scriptpath "tests/E2E"
    $PesterConfiguration.Run.PassThru = $true
    $PesterConfiguration.Output.Verbosity = 'Detailed'
    $PesterResults = Invoke-Pester -Configuration $PesterConfiguration
    if($PesterResults.FailedCount -gt 0 -or $PesterResults.FailedContainersCount -gt 0){
        Throw "$($PesterResults.FailedCount) end-to-end tests failed"
    }
}

if($Wiki.IsPresent){
    #? docs/ stays the source of truth, the wiki is generated from it: one page per UserGuide section, one per command, a Commands index and a sidebar
    $WikiPath = Join-Path $Scriptpath "wiki"
    $DocsPath = Join-Path $Scriptpath "docs"
    $RepoURL = "https://github.com/insomniacc/PSSnow"
    $RawURL = "https://raw.githubusercontent.com/insomniacc/PSSnow/main"
    if(Test-Path $WikiPath){ Remove-Item $WikiPath -Recurse -Force }
    [void](New-Item $WikiPath -ItemType Directory)

    function Get-WikiAnchor([string]$Heading){ ($Heading.Trim().ToLower() -replace '[^a-z0-9 _-]','') -replace ' ','-' }
    function Get-WikiPageName([string]$Title){ ($Title -replace '[^A-Za-z0-9]+',' ').Trim() -replace ' ','-' }
    function Write-WikiPage([string]$Name, [string[]]$Lines){
        [System.IO.File]::WriteAllText((Join-Path $WikiPath "$Name.md"), (($Lines -join "`n").Trim() + "`n"), [System.Text.UTF8Encoding]::new($false))
    }

    #? Split the UserGuide into a page per top level heading (ignoring '#' comment lines in code blocks), and record which page each heading is on
    $Commands = @((Get-ChildItem (Join-Path $DocsPath "functions") -Filter *.md).BaseName)
    $GuidePages = [ordered]@{}
    $PageTitles = @{}
    $Anchors = @{}
    $Page = $null
    $InCode = $false
    foreach($Line in [System.IO.File]::ReadAllLines((Join-Path $DocsPath "UserGuide.MD"))){
        if($Line -match '^\s*```'){ $InCode = -not $InCode }
        if(-not $InCode -and $Line -match '^(#{1,6}) +(.+?)\s*$'){
            if($Matches[1].Length -eq 1){
                $Page = Get-WikiPageName $Matches[2]
                #? A section named after a command (e.g Invoke-SNOWRestMethod) would replace the command's page
                if($Page -in $Commands){ $Page = "$Page-Guide" }
                $PageTitles[$Page] = $Matches[2]
                $GuidePages[$Page] = [System.Collections.Generic.List[string]]::new()
                $Anchors[(Get-WikiAnchor $Matches[2])] = $Page
                continue
            }
            $Anchor = Get-WikiAnchor $Matches[2]
            if(-not $Anchors.ContainsKey($Anchor)){ $Anchors[$Anchor] = $Page }
        }
        if($Page){ $GuidePages[$Page].Add($Line) }
    }
    foreach($Skip in 'Table-of-contents','Function-Documentation'){ $GuidePages.Remove($Skip) }

    function Convert-WikiLink([string]$Text, [string]$CurrentPage){
        $Text = [regex]::Replace($Text, '\]\((?:docs/UserGuide\.MD)?#([^)\s]+)\)', [System.Text.RegularExpressions.MatchEvaluator]{
            param($Match)
            $Anchor = $Match.Groups[1].Value
            $Target = $Anchors[$Anchor]
            if(-not $Target -or ($Target -eq $CurrentPage -and $Match.Value -notlike '*UserGuide*')){ return "](#$Anchor)" }
            if((Get-WikiAnchor $PageTitles[$Target]) -eq $Anchor){ return "]($Target)" }
            "]($Target#$Anchor)"
        })
        $Text = [regex]::Replace($Text, '\]\((?:https://github\.com/insomniacc/PSSnow/blob/main/)?(?:docs/)?functions/([A-Za-z0-9-]+)\.md\)', ']($1)')
        $Text = $Text -replace '\]\((?:docs/)?functions/?\)', '](Commands)'
        $Text = $Text -replace '\]\(docs/UserGuide\.MD\)', "]($(@($GuidePages.Keys)[0]))"
        $Text = $Text -replace '\]\((?:docs/)?images/', "]($RawURL/docs/images/"
        $Text = $Text -replace '\]\(docs/([^)]+\.(?:png|gif|jpg))\)', "]($RawURL/docs/`$1)"
        $Text = $Text -replace '\]\(/?((?:docs/)?[^)#:]+\.(?:md|MD))\)', "]($RepoURL/blob/main/`$1)"
        $Text
    }

    foreach($Name in $GuidePages.Keys){
        Write-WikiPage -Name $Name -Lines (Convert-WikiLink -Text ($GuidePages[$Name] -join "`n") -CurrentPage $Name)
    }

    #? Home is the README
    Write-WikiPage -Name "Home" -Lines (Convert-WikiLink -Text ([System.IO.File]::ReadAllText((Join-Path $Scriptpath "README.md"))) -CurrentPage "Home")

    #? Command pages without the platyPS front matter and title (the wiki shows the page name)
    foreach($Command in $Commands){
        $Content = [System.IO.File]::ReadAllText((Join-Path $DocsPath "functions/$Command.md"))
        $Content = $Content -replace '(?s)^---.*?---\s*', '' -replace "^# $Command\s*", ''
        $Content = $Content -replace '\[https://github\.com/insomniacc/PSSnow/(?:blob/main/docs/functions/[A-Za-z0-9-]+\.md|wiki/[A-Za-z0-9-]+)\]\(https://github\.com/insomniacc/PSSnow/(?:blob/main/docs/functions/([A-Za-z0-9-]+)\.md|wiki/([A-Za-z0-9-]+))\)', '[$1$2]($1$2)'
        Write-WikiPage -Name $Command -Lines (Convert-WikiLink -Text $Content -CurrentPage $Command)
    }

    #? Commands index, grouped by the API each command uses
    $GroupTitles = [ordered]@{
        Public = 'General'; table = 'Table API'; attachment = 'Attachment API'; batch = 'Batch API'; import = 'Import Set API'
        sn_sc = 'Service Catalog API'; cmdb = 'CMDB Instance and Identification and Reconciliation APIs'; sn_chg_rest = 'Change Management API'
        email = 'Email API'; sn_km_api = 'Knowledge Management API'; sn_cicd = 'CI/CD API'; global = 'User Role Inheritance API'; stats = 'Aggregate API'
    }
    $Groups = Get-ChildItem (Join-Path $ModulePath "Public") -Recurse -Filter *.ps1 | Group-Object { $_.Directory.Name } -AsHashTable -AsString
    $Index = [System.Collections.Generic.List[string]]::new()
    foreach($Folder in $GroupTitles.Keys){
        if(-not $Groups.ContainsKey($Folder)){ continue }
        $Index.Add("## $($GroupTitles[$Folder])")
        foreach($Command in ($Groups[$Folder].BaseName | Sort-Object)){
            if($Command -notin $Commands){ continue }
            $Synopsis = ([System.IO.File]::ReadAllText((Join-Path $DocsPath "functions/$Command.md")) -split "## SYNOPSIS")[1] -split "##" | Select-Object -First 1
            $Index.Add("- [$Command]($Command): $(($Synopsis -replace '\s+',' ').Trim())")
        }
        $Index.Add("")
    }
    Write-WikiPage -Name "Commands" -Lines $Index

    $Sidebar = @("**[Home](Home)**", "", "**User Guide**") + @($GuidePages.Keys | ForEach-Object { "- [$($PageTitles[$_])]($_)" }) + @("", "**[Commands](Commands)**")
    Write-WikiPage -Name "_Sidebar" -Lines $Sidebar
    Write-Host "Wiki pages written to $WikiPath ($(@(Get-ChildItem $WikiPath).Count) pages)"
}

if($Documentation.IsPresent){
    try{
        Import-Module -Name platyPS -ErrorAction Stop
    }catch{
        Throw "platyPS module is required. Please use 'Install-Module platyPS'"
    }
    Import-Module (Join-Path $ModulePath "$ProjectName.psd1") -Force

    $DocsPath = Join-Path $Scriptpath "docs/functions"
    if(Test-Path $DocsPath){
        Get-ChildItem -Path $DocsPath -Recurse | Remove-Item -Recurse -Force
    }else{
        New-Item $DocsPath -ItemType Directory -Force | Out-Null
    }

    # Create docs with platyPS.
    ForEach($Command in (Get-Command -Module $ProjectName -CommandType Function)){
        $NewMarkdownSplat = @{
            Command          = $Command.Name
            OutputFolder     = $DocsPath
            Encoding         = [System.Text.Encoding]::UTF8
            OnlineVersionUrl = "docs/functions/$($Command.Name).md" #repo relative path
            UseFullTypeName  = $true
            Force            = $true
        }
        New-MarkdownHelp @NewMarkdownSplat | Out-Null
    }

    # Make some minor adjustments to the output, input/output header fix, syntax highlighting and parameter descriptions
    Get-ChildItem -Path $DocsPath -Filter "*.md" -Recurse | Foreach-Object {
        $DocPath = $_.FullName
        $Command = Get-Command $_.BaseName
        $StringDoc = (Get-Content -Path $DocPath -Raw) -replace "\r\n", "`n"

        #Fix input/output
        $StringDoc = $StringDoc -replace "(## .*PUTS\n\n)### ", "`$1"

        #Powershell syntax highlighting
        $StringDoc = $StringDoc -replace "(### EXAMPLE \d+)\n``````\n", "`$1`n``````powershell`n"

        #? Parameter descriptions platyPS cannot resolve: inherited (dynamic) template parameters, table field parameters and ProgressAction
        $TemplateFunction = if($Command.Definition -match 'TemplateFunction\s+"([^"]+)"'){ $Matches[1] }
        $StringDoc = [regex]::Replace($StringDoc, '\{\{ Fill (\w+) Description \}\}', {
            param($Match)
            $Name = $Match.Groups[1].Value
            if($Name -eq 'ProgressAction'){
                'Determines how PowerShell responds to progress updates (common parameter).'
            }elseif($TemplateFunction -and (Get-Command $TemplateFunction).Parameters.ContainsKey($Name)){
                (Get-Help $TemplateFunction -Parameter $Name).description.Text -join ' '
            }elseif($TemplateFunction -eq 'Get-SNOWObject'){
                "Returns records where the '$Name' field matches this value."
            }elseif($TemplateFunction){
                "Value for the '$Name' field."
            }else{
                $Match.Value
            }
        })

        [System.IO.File]::WriteAllText($DocPath, $StringDoc, [System.Text.UTF8Encoding]::new($false))
    }

    $Unfilled = Select-String -Path (Join-Path $DocsPath "*.md") -Pattern '\{\{ Fill'
    if($Unfilled){
        Write-Warning "$(@($Unfilled).Count) parameter descriptions are missing:`n$($Unfilled -join "`n")"
    }
}

if($PSCmdlet.ParameterSetName -in @('Bump','Specific')){
    $ManifestPath = Join-Path $ModulePath "$ProjectName.psd1"
    $Manifest = Test-ModuleManifest $ManifestPath -ErrorAction Stop
    [System.Version]$version = $Manifest.Version

    if($PSCmdlet.ParameterSetName -eq "Bump"){
        [String]$NewVersion = switch ($BumpVersion){
            "Major" {
                New-Object -TypeName System.Version -ArgumentList ($version.Major, 0, 0)
            }
            "Minor" {
                New-Object -TypeName System.Version -ArgumentList ($version.Major, ($version.Minor+1), 0)
            }
            "Patch" {
                New-Object -TypeName System.Version -ArgumentList ($version.Major, $version.Minor, ($version.Build+1))
            }
        }
    }elseif($PSCmdlet.ParameterSetName -eq "Specific"){
        [String]$NewVersion = $SpecificVersion
    }

    Update-ModuleManifest -Path $ManifestPath -ModuleVersion $NewVersion
}