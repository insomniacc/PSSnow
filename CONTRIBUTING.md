#Contributing
## References & External Documentation
### ServiceNow
[REST API reference](https://docs.servicenow.com/bundle/tokyo-application-development/page/build/applications/concept/api-rest.html)
### VSCode
[Better comments](https://marketplace.visualstudio.com/items?itemName=aaron-bond.better-comments) is used throughout this repo, it is recommended to install this extension.

## Authentication
All commands initiating either an `Invoke-WebRequest` or `Invoke-RestMethod` against servicenow must have `Assert-SNOWAuth`.
## Testing
Please ensure pester tests pass and correct any flagged error/warning rules by script analyzer.  
All TableAPI functions have pester tests already, but any new functionality out side the normal framework will also need to be tested separately.  

```powershell
./Build.ps1 -Test        #PSScriptAnalyzer and the Pester unit tests (mocked, no instance needed)
./Build.ps1 -EndToEnd    #End-to-end tests against a live instance, see tests/E2E/PSSnow.E2E.Tests.ps1 for the PSSNOW_E2E_* environment variables
./Build.ps1 -Wiki        #Builds the GitHub wiki pages from docs/ into ./wiki (published when a pull request is merged into main, or on a push whose commit message contains [wiki])
```

The end-to-end tests create and remove their own records (named with a random `PSSnowE2E<number>` tag), so run them against a developer instance as an admin. They are worth running on both PowerShell 7 and Windows PowerShell 5.1 before a release.

## Documentation
docs/ is the source of truth: the UserGuide and the command reference (docs/functions, generated from the comment based help with `./Build.ps1 -Documentation`). The wiki is generated from it, so edit docs/ rather than the wiki.

## Commits & Versioning
The module is released following [Semantic Versioning](https://semver.org/). E.g Major.Minor.Patch  
[KeepAChangelog](https://keepachangelog.com/en/1.0.0/) standard is used for commits & changelog entries.  
Also please see [ChangeLogManagement](https://github.com/natescherer/ChangelogManagement).

## Pull Requests / Merging
Changes reach main through pull requests. Three GitHub Actions workflows handle testing and releases:

- **PesterTests** (pull requests into main): PSScriptAnalyzer and the Pester unit tests on Windows PowerShell 5.1 and PowerShell 7 (Windows, Linux, macOS), plus a check that `ModuleVersion` in src/PSSnow.psd1 has not been released yet. The `PesterTests` check must pass before a pull request can be merged. It does not run on pushes to other branches.
- **Release** (merge into main): packages the module, publishes it to the PowerShell Gallery, tags the commit `v<ModuleVersion>` and creates a GitHub release with the package and that version's CHANGELOG section.
- **Wiki** (merge into main, or a push to any branch whose last commit message contains `[wiki]`): publishes docs/ to the GitHub wiki.

Every merge into main is a release, so a pull request into main needs a new `ModuleVersion` and a matching `## [<version>]` section in CHANGELOG.md.