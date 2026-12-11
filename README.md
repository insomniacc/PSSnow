![PSSnow - PowerShell module for the ServiceNow APIs](docs/PSSnowBanner.png)

[![Release](https://github.com/insomniacc/PSSnow/actions/workflows/release.yml/badge.svg)](https://github.com/insomniacc/PSSnow/actions/workflows/release.yml)
[![PSSnow](https://img.shields.io/powershellgallery/v/PSSnow.svg?style=flat-square&label=PowerShell%20Gallery)](https://www.powershellgallery.com/packages/PSSnow/)
![powershell gallery](https://img.shields.io/powershellgallery/dt/PSSnow)
[![License](https://img.shields.io/badge/license-GPL&ndash;3.0-blue.svg)](https://github.com/insomniacc/PSSnow/blob/main/LICENSE) 
<a href="https://www.buymeacoffee.com/insomniacc"><img src="https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png" height="20px"></a>

![Windows](https://img.shields.io/badge/Windows-0078D6?logo=data:image/svg%2bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0id2hpdGUiIGQ9Ik0wIDBoMTF2MTFIMHpNMTMgMGgxMXYxMUgxM3pNMCAxM2gxMXYxMUgwek0xMyAxM2gxMXYxMUgxM3oiLz48L3N2Zz4=)
![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)
![macOS](https://img.shields.io/badge/macOS-000000?logo=apple&logoColor=white)
![PowerShell 5.1](https://img.shields.io/badge/PowerShell-5.1-5391FE?logo=data:image/svg%2bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIyLjUiIGQ9Ik0zIDVsNyA3LTcgN00xMiAxOWg5Ii8%2BPC9zdmc%2B)
![PowerShell 7+](https://img.shields.io/badge/PowerShell-7%2B-5391FE?logo=data:image/svg%2bxml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCI%2BPHBhdGggZmlsbD0ibm9uZSIgc3Ryb2tlPSJ3aGl0ZSIgc3Ryb2tlLXdpZHRoPSIyLjUiIGQ9Ik0zIDVsNyA3LTcgN00xMiAxOWg5Ii8%2BPC9zdmc%2B)
 
## Summary
A PowerShell module for interacting with the various ServiceNow REST APIs.  

This module has a framework built around the Table API allowing it to support any ServiceNow instance.  
Focusing on the Table API initially for CRUD operations, this module also supports batch, attachment, import, service catalog, CMDB, identification and reconciliation, change management, CI/CD (including update sets), user role inheritance, email, knowledge and aggregate APIs.  
I've built this in my spare time, if you do find it useful I would greatly appreciate any [feedback](https://github.com/insomniacc/PSSnow/issues/new/choose) or [support](https://www.buymeacoffee.com/insomniacc).

<details>
<summary>A bit more...</summary>
This is the first public module I've released so please go easy 😀.<br>
As always, ensure you understand any scripts before you run them and make sure to do your own testing. <br>
If you do find any bugs, it's still early days, so please help me improve and log an issue.  <br>
<br>
I've worked for a few large orgs with vastly different implementations of ServiceNow, some more out of the box, others heavily modified. Finding a suitable 'one size fits all' module was quite hard and I ended up building from scratch or improving existing modules in each case. Either way it was very time consuming. Some of the gallery modules out there I found either 1. very lacking in functionality or 2. locked behind a paywall. This repo is hopefully my solution to fill the gap.
</details>

11/12/26 Update: Sorry to all those who found this module useful, I released it and well, life got busy, I got a new job that didn't use ServiceNow, and it went stale. I didn't really have the personal time to keep this updated like I thought I would.  
I came back to this and more recently started using it in my current job, and I realised it had issues, partly due to changes SN side over the years since this was released.  
Adopting Claude's help - but also trying to keep certain standards, I've brought this back up to scratch, given it wayyy more coverage of the API, performed full end to end testing on live instances, there's lots more cmdlets, better error handling and error message feedback, and issues that previously existed are now gone. As always, I appreciate any feedback, if you find issues, log them and let me know, and I'll try to address them wherever possible.  

Please keep in mind, there's a LOT of changes between v1.3.2 and v2.0.0, some changes are considered breaking, so be sure to test before upgrading.  

## Key Features

- Cross compatible OS and PS versions: Windows, Linux and macOS, on Windows PowerShell 5.1 and PowerShell 7+
- Handles rate limited requests, and retries transient failures
- Supports OAuth client credentials (recommended), with automatic token renewal. See [Authentication](docs/UserGuide.MD#authentication)
- Supports any instance URL, including custom domains
- Errors include the message returned by ServiceNow
- Supports using proxies
- Auto paginated calls
- Provides generic 'template' functions to interact with all tables
- Provides table specific functions with auto-complete
- Batching calls is as easy as wrapping your existing code with a scriptblock
- Attachments can be passed through without the need to interact with the filesystem
- Service Catalog requests and incidents can be automated
- Deployments (applications, plugins, update sets, ATF test suites and instance scans) can be automated from CI/CD pipelines
- Filters/Queries can be copied directly from ServiceNow and used in table GET commands
- Dot walking across tables is possible
- Get the variables for a specified RITM  
(values for all fields logged in a request form)

Currently supports the following APIs:
 - Table
 - Batch
 - Import
 - Attachment
 - Aggregate
 - Service Catalog
 - CMDB Instance & CMDB Meta
 - Identification and Reconciliation
 - Change Management
 - Email
 - Knowledge Management
 - CI/CD & CI/CD Update Set
 - User Role Inheritance

## Installation
```powershell
Install-Module -Name PSSnow -Repository PSGallery -Force
```
## Quick start
```powershell
#OAuth client credentials is the recommended way to authenticate, see the user guide for setting up the instance
Set-SNOWAuth -Instance "InstanceName" -ClientID $ClientID -ClientSecret (Read-Host -Prompt "Client secret" -AsSecureString)
Get-SNOWIncident -active $true -Limit 5
```

## Usage
- [User Guide](https://github.com/insomniacc/PSSnow/wiki) (generated from [docs/UserGuide.MD](docs/UserGuide.MD))
- [Command reference](https://github.com/insomniacc/PSSnow/wiki/Commands) (generated from [docs/functions](docs/functions))
- [Function builder](docs/functionBuilder.MD)

## Reporting Issues and Feedback
- [File a bug report](https://github.com/insomniacc/PSSnow/issues/new?assignees=&labels=bug&template=bug_report.md)
- [Raise a feature request](https://github.com/insomniacc/PSSnow/issues/new?assignees=&labels=enhancement&template=feature_request.md)
- [Something else](https://github.com/insomniacc/PSSnow/issues/new/choose)

## Contributing
- [Contributing](/CONTRIBUTING.md)

## Changelog
- [Changelog](/CHANGELOG.md)

## Roadmap
- [Milestones](https://github.com/insomniacc/PSSnow/milestones)