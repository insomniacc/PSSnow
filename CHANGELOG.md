# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.0.1] - 2026-12-11
### Added
- New-SNOWApprover adds an approver to a request, requested item, catalog task, change request or standard change proposal ([#26](https://github.com/insomniacc/PSSnow/issues/26)). `-sysapproval` is required, and with `-PassThru` it warns when ServiceNow does not save the approver (other task types)
- Remove-SNOWApprover
- UserGuide: Approvals section (adding approvers, approving, rejecting or changing a decision, and reassigning by removing and adding an approval)
- Set-SNOWRITMVariable sets multi-row variable sets ([#51](https://github.com/insomniacc/PSSnow/issues/51)): `-Name` takes the variable set's internal name and `-Value` its rows (hashtables, the rows from Get-SNOWRITMVariableSet -IncludeMultiRow, or JSON), which replace the existing rows

### Changed
- Set-SNOWApprover help: examples for approving, rejecting and changing a decision, parameter descriptions, and how to reassign an approval (the approver of an existing approval cannot be changed)
- Function documentation brought up to date with the comment based help (Get-SNOWSCCart, Invoke-SNOWWebRequest, Invoke-SNOWRestMethod, Undo-SNOWCICDUpdateSet)

### Fixed
- Set-SNOWRITMVariable with the name of a multi-row variable set column changed an unused value and reported success, it now writes an error ([#51](https://github.com/insomniacc/PSSnow/issues/51))
- Get commands and Get-SNOWAttachment with a `-Limit` within the page size returned fewer records than the limit when ServiceNow left out records the user cannot read, they now request more pages until the limit is reached ([#67](https://github.com/insomniacc/PSSnow/issues/67))
- A page that cannot be read as JSON (e.g cut short by the instance with a large page size) is requested again at half the size with a warning, and writes a clear error at 100 records, instead of a JSON conversion error ([#67](https://github.com/insomniacc/PSSnow/issues/67))
- Remove-SNOW* table commands wrote a blank line to the output
- Set-SNOWRITMVariable can clear a variable (`-Value ""`)

## [2.0.0] - 2026-12-11
### Breaking changes
- Errors are non-terminating (the module no longer sets `$ErrorActionPreference = "Stop"`), so one failed record no longer stops a pipeline and nothing is returned for it. Use `-ErrorAction Stop` to stop on the first error. Scripts that call `Invoke-SNOWWebRequest` directly in try/catch need `-ErrorAction Stop` for the catch block to run
- Get-SNOWAttachment `-PassThru` returns binary content as a byte array (text, JSON and XML are still returned as text)
- Invoke-SNOWBatch `-ScriptBlock` runs the scriptblock as is in the caller's scope; non batch commands (e.g Get-SNOW*) inside it run as normal
- Invoke-SNOWSCCart requires an action (`-Empty`, `-Checkout` or `-SubmitOrder`) and New-SNOWSCCartItem requires a quantity of at least 1
- Query strings are percent encoded as UTF-8 (`%20` rather than `+` for spaces)
- AppVeyor replaced by GitHub Actions

### Added
- Change Management API: Get/New/Set/Remove-SNOWChange, Get-SNOWChangeModel, Get-SNOWStandardChangeTemplate, Get-SNOWChangeState, Set-SNOWChangeApproval, Get-SNOWChangeCI, Add-SNOWChangeCI, Start-SNOWChangeConflictCheck, Get-SNOWChangeConflict, Stop-SNOWChangeConflictCheck, Update-SNOWChangeRisk, Update-SNOWChangeImpactedService, Get-SNOWChangeSchedule, Set-SNOWChangeSchedule, Get-SNOWChangeWorker (`-Wait` on asynchronous operations)
- CI/CD API: Get-SNOWCICDProgress (`-Wait`, `-InstanceScan`), Install-SNOWCICDApp, Publish-SNOWCICDApp, Undo-SNOWCICDApp, Install-SNOWCICDBatch, Get-SNOWCICDBatchResult, Undo-SNOWCICDBatch, Enable-SNOWCICDPlugin, Undo-SNOWCICDPlugin, Import-SNOWCICDApp, Sync-SNOWCICDSourceControl, Start-SNOWCICDTestSuite, Get-SNOWCICDTestSuiteResult, Start-SNOWCICDInstanceScan
- CI/CD Update Set API: New-SNOWCICDUpdateSet, Receive-SNOWCICDUpdateSet, Test-SNOWCICDUpdateSet (preview), Install-SNOWCICDUpdateSet (commit, including several update sets in order), Undo-SNOWCICDUpdateSet (back out). Undo-SNOWCICDUpdateSet accepts `local_update_set_id` from the pipeline, so the progress of a commit can be piped into a back out
- Service Catalog API: Get-SNOWSCCatalog, Get-SNOWSCCategory, Get-SNOWSCCatalogItem, New-SNOWSCOrder (order now), Invoke-SNOWSCRecordProducer, Set-SNOWSCCartItem, Remove-SNOWSCCartItem, Invoke-SNOWSCCart `-SubmitOrder`, Get-SNOWSCWishlist, New-SNOWSCWishlistItem, Get-SNOWSCOrderGuideItem, Invoke-SNOWSCOrderGuide (adds the order guide's items to the cart), Get-SNOWSCInvalidDelegatedUser, Test-SNOWSCItemDelegation, Get-SNOWSCDeliveryAddress, Get-SNOWSCVariableDisplayValue
- Get-SNOWSCCart returns an `items` property combining the item groups ServiceNow returns per recurring frequency, so cart items can be piped into Set-SNOWSCCartItem and Remove-SNOWSCCartItem
- CMDB Instance API: Get/New/Set-SNOWCMDBInstance (including `-Replace` for a full update), New/Remove-SNOWCMDBRelation
- CMDB Meta API: Get-SNOWCMDBMeta
- Identification and Reconciliation API: Invoke-SNOWIdentifyReconcile (including `-Simulate` and the enhanced options)
- Import Set API: New-SNOWImport `-Records` (insertMultiple, with `-MultiImportSetID` and `-RunAfter`), Get-SNOWImport
- Attachment API: Rename-SNOWAttachment, Get/New/Set/Remove-SNOWAttachmentAttribute
- Email API: Send-SNOWEmail, Get-SNOWEmail
- Knowledge Management API: Get-SNOWKnowledgeArticle, Get-SNOWKnowledgeArticleAttachment
- User Role Inheritance API: Get-SNOWUserRoleInheritance
- Table commands: Get/New/Set-SNOWProblem, Get/New/Set/Remove-SNOWChangeTask, Get/New/Remove-SNOWUserGroupMember
- Set-SNOWAuth supports any instance URL (custom domains, servicenowservices.com etc.), `-Instance` accepts a name, host name or URL
- Set-SNOWAuth OAuth client credentials grant (omit `-Credential`)
- OAuth falls back to the original grant when the refresh token has expired
- Automatic retries with backoff for 502, 503, 504, and timeouts / connection failures on non POST requests (`-MaxRetries` on Set-SNOWAuth, default 3)
- Errors include the message and detail returned by ServiceNow (including the CI/CD API's `result.error`, `status_message` and `status_detail`), and say when an API is not available on the instance (e.g a plugin that is not installed)
- A failed request writes one error, attributed to the command that was called (e.g `Set-SNOWUser:` with your own line and a `FullyQualifiedErrorId` of `SNOWWebRequestFailed,Set-SNOWUser`), adds one record to `-ErrorVariable`, and its message ends with the request URI. Retried failures and OAuth grant fallbacks add no records
- Set-SNOWPagination to change the page size used by auto paginated calls (default 1000)
- Invoke-SNOWBatch writes errors for failed requests within a batch, and resubmits unserviced requests (`-MaxRetries`, default 2)
- Remove-SNOW* table commands support batching
- Get-SNOWRITMVariableSet `-IncludeMultiRow` for multi-row variable sets
- New-SNOWUser / Set-SNOWUser `-user_password` accepts a SecureString
- Parameter descriptions for all commands in the function documentation
- Pester tests for all new commands, the aggregate API and Invoke-SNOWWebRequest
- End-to-end tests (tests/E2E) that run against a live instance when the `PSSNOW_E2E_*` environment variables are set, with `./Build.ps1 -EndToEnd`. They cover authentication, the Table, Attachment, Batch, Import Set, Email, Service Catalog, Change Management, CMDB, Identification and Reconciliation and Knowledge APIs, remove what they create, and pass on PowerShell 7 and Windows PowerShell 5.1. `./Build.ps1 -Test` excludes them
- `./Build.ps1 -Wiki` builds GitHub wiki pages from docs/ (a page per UserGuide section, a page per command, a Commands index and a sidebar), published when a pull request is merged into main, or on a push whose commit message contains [wiki]
- Unit tests for the system proxy lookup in Set-SNOWAuth (proxy, bypass list, no proxy and PAC results)

### Changed
- Paginated table queries are ordered by sys_id when no order is specified, so records are not repeated or skipped between pages
- The developer instance hibernation check in Set-SNOWAuth only runs for dev instances, and no longer fails if stats.do is blocked
- The manifest no longer requires System.Web. It is loaded only when New-SNOWAttachment detects a file's MIME type in Windows PowerShell 5.1
- OAuth token requests use the `-WebCallTimeoutSeconds` timeout and basic parsing, like every other request
- The rate limit error shows the limit and the time until reset in whole seconds
- Help links (`.LINK`, `Get-Help -Online`) and the README point at the wiki
- UserGuide: what the Import Set and Knowledge APIs are for, and "Things to know" lists for the Batch, Import Set, Service Catalog, Knowledge and CI/CD APIs with behaviour found in live testing. The Pagination section explains why a `-Limit` within the page size can return fewer records, and Combining queries and parameters now describes the name-value pairs
- UserGuide: new section on moving update sets between instances (register the source, retrieve, preview, commit, preview problems and back outs), tested across two instances
- Documentation recommends OAuth client credentials, with instance set up steps, secret storage and the roles needed by an integration user. The OAuth password grant is documented as legacy and basic authentication as not recommended
- Pester 6.3.0 is now required to run the tests

### Fixed
- Get commands paginating indefinitely (e.g Get-SNOWSCTask -number). Lookups by -Number or -Sys_ID are now a single call, and pagination is bounded by X-Total-Count and -Limit as well as the Link header
- Pagination looping forever when the pagination default was not set (e.g after Set-SNOWAuth -AuthObject)
- Paginated calls with -Limit continuing to request empty pages past the end of the results
- Parameters such as -active $false being silently ignored in get commands
- Table specific parameters (e.g -number, -active) being ignored when combined with -Query. They are sent as name-value pairs alongside it, so display values work (e.g `Get-SNOWIncident -Query "priority=1" -state Closed`)
- Queries not being URL encoded (Get commands, Get-SNOWAttachment, Get-SNOWStatistic), and URLs containing an empty query (`?&`)
- Rate limit handling failing to sleep (Start-Sleep argument parsing) and parsing of the reset time
- PS version checks using string comparison (e.g 7.10 was treated as lower than 7.4)
- -SkipHeaderValidation being passed through on PS 5.1
- New/Set table commands modifying the hashtable passed to -Properties, and failing when a key was supplied in both -Properties and as a parameter
- Get-SNOWAttachment `-PassThru` corrupting binary attachments, overwriting existing files when the overwrite prompt was declined, and returning the prompt result in the output
- Get-SNOWStatistic -Fields without -FieldAggregation generating an invalid request
- Invoke-SNOWBatch `-ScriptBlock` silently doing nothing when used in a script or function (local variables were not visible)
- Invoke-SNOWBatch failing on responses with no body (e.g DELETE) and in parallel runspaces where the module was not in PSModulePath
- New-SNOWAttachment, Set-SNOWUserPhoto and New-SNOWUser `-photo` reading relative paths from the process directory instead of the current location
- File names with special characters (`&`, `#`, `+`) breaking New-SNOWAttachment
- Service Catalog commands sending non ASCII characters incorrectly on PS 5.1 (missing UTF-8 charset)
- Set-SNOWUserPhoto removing the existing photo before the change was confirmed
- Get-SNOWRITMVariableSet failing when a variable name is repeated across variable sets
- Set-SNOWAuth ignoring proxy bypass lists for the instance (detection tested against google.com)
- New-SNOWUser warning referencing a non existent command
- RITM variable aliases (Get-SNOWSCRequestedItemVariable, Get-SNOWSCRequestedItemVariableSet, Set-SNOWSCRequestedItemVariable) not being exported
- Test-ModuleManifest and Update-ModuleManifest failing on PowerShell 7 outside Windows
- Manifest license link
- Build.ps1 version bump never running, not enforcing the minimum Pester version, and documentation line endings
- Pester tests now run on PS Core and non-Windows platforms
- Windows PowerShell 5.1: `-ErrorVariable` no longer collects a spurious `StopUpstreamCommandsException` from Invoke-SNOWBatch and limited table reads
- Build.ps1 reported "ScriptAnalyzer checks passed" when PSScriptAnalyzer was not installed
- PowerShell 7.4+: `-WebCallTimeoutSeconds` only limited stalls while reading a response, so a request to an unresponsive instance (including the OAuth token request) never timed out. The wait for the response is now limited too
- Invoke-SNOWBatch: a response cut short by the batch output size limit failed to parse, it is now reported as a failed request with the ServiceNow message ("Max output size reached")

## [1.3.2] - 2024-05-26
### Fixed
- fixed issued with TimeoutSec on Invoke-SNOWWebRequest in PS 7.3

## [1.3.1] - 2024-04-20
### Fixed
- fixed issued with utf-8 character encoding on update and create table API functions

## [1.3.0] - 2024-03-31
### Added
- -BypassDefaultProxy added to Set-SNOWAuth

### Fixed
- Fixed Content-Type errors on table SET commands

## [1.2.0] - 2023-08-23
### Added
- Added Invoke-SNOWWebRequest as a wrapper for Invoke-WebRequest/RestMethod, which handles rate limiting, auth & proxy auth.
- Proxy auth support added to Set-SNOWAuth and all relevant commands
- WebCallTimeoutSeconds added to Set-SNOWAuth

## [1.1.0] - 2023-04-06
### Added
- Invoke-SNOWRestMethod
- Get/New/Remove/Set-SNOWUserGroup
- Get-SNOWSCOrderGuide
- Get-SNOWSCItem
- Get/New/Remove/Set-SNOWLocation
- Get/New/Remove/Set-SNOWDepartment
- Get/New/Set-SNOWCMDBCI
- Get/Set-SNOWApprovalGroup
- Set-SNOWRITMVariable
- Improved error handling on Set-SNOWAuth
- Get-SNOWAuth

### Fixed
- Get-SNOWRITMVariableSet removed RITM lookup by LIKE and replaced with =
- Get-SNOWRITMVariableSet parameter sets fixed

## [1.0.1] - 2023-03-28
### Added
- Set-SNOWAuth Aliveness check for developer instances

### Removed
- Defunct -Number param from Set/New table commands

## [1.0.0] - 2023-03-24
### Fixed
- Oauth auto refresh

## [0.0.4] - 2023-03-22
### Added
- PsScriptAnalyzer rule suppression for known exceptions
- ServiceCatalog API: New-SNOWSCCartItem
- ServiceCatalog API: Invoke-SNOWSCCart
- ServiceCatalog API: Get-SNOWSCCart

### Fixed
- Issue with Set-SNOWUserPhoto posting to a static record
- Get-SNOWAttachment Oauth issue for -PassThru requests

## [0.0.3] - 2023-03-21
### Fixed
- Oauth token auto refresh issue

## [0.0.2] - 2023-03-20
### Added
- Import API support: New-SNOWImport
- Oauth support (auto refreshes token)
- number/sys_id added to Get-SNOWRITMVariableSet output

### Changed
- Renamed Get-SNOWRITMVariable to Get-SNOWRITMVariableSet

## [0.0.1] - 2023-03-18
### Added
- Get-SNOWRITMVariable
- New/Get/Set Table functions: *-SNOWApprover, *-SNOWChangeRequest, *-SNOWIncident, *-SNOWSCRequest, *-SNOWSCRequestedItem, *-SNOWSCTask, *-SNOWTask
- Function Builder to auto generate TableAPI functions based on metadata from SNOW
- Attachment API support with Get/New/Remove-SNOWAttachment
- Aggregate API support with Get-SNOWStats
- New-SNOWUserPhoto with batch support
- Batch API support with Invoke-SNOWBatch (Can be used as a wrapper function around supporting commands)
- TABLE API support with Get/New/Set/Remove-SNOWObject (these core functions provide the template for all other table functions)
- TABLE API framework with private functions supporting CRUD operations.

[Unreleased]: https://github.com/insomniacc/PSSnow/compare/v1.3.2..HEAD
[1.3.2]: https://github.com/insomniacc/PSSnow/compare/v1.3.1..v1.3.2
[1.3.1]: https://github.com/insomniacc/PSSnow/compare/v1.3.0..v1.3.1
[1.3.0]: https://github.com/insomniacc/PSSnow/compare/v1.2.0..v1.3.0
[1.2.0]: https://github.com/insomniacc/PSSnow/compare/v1.1.0..v1.2.0
[1.1.0]: https://github.com/insomniacc/PSSnow/compare/v1.0.1..v1.1.0
[1.0.1]: https://github.com/insomniacc/PSSnow/compare/v1.0.0..v1.0.1
[1.0.0]: https://github.com/insomniacc/PSSnow/compare/v0.0.4..v1.0.0
[0.0.4]: https://github.com/insomniacc/PSSnow/compare/v0.0.3..v0.0.4
[0.0.3]: https://github.com/insomniacc/PSSnow/compare/v0.0.2..v0.0.3
[0.0.2]: https://github.com/insomniacc/PSSnow/releases/tag/v0.0.2
[0.0.1]: https://github.com/insomniacc/PSSnow/releases/tag/v0.0.2