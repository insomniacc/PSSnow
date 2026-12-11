# Table of contents
- [Authentication](#authentication)
- [Table API](#table-api)
    - [Get-SNOWObject](#get-snowobject)
    - [Set-SNOWObject](#set-snowobject)
    - [New-SNOWObject](#new-snowobject)
    - [Remove-SNOWObject](#remove-snowobject)
- [RITM Variables](#ritm-variables)
- [Approvals](#approvals)
- [Attachment API](#attachment-api)
- [Batch API](#batch-api)
- [Import API](#import-api)
- [ServiceCatalog API](#servicecatalog-api)
- [CMDB Instance API](#cmdb-instance-api)
- [Identification and Reconciliation API](#identification-and-reconciliation-api)
- [Change Management API](#change-management-api)
- [Email API](#email-api)
- [Knowledge Management API](#knowledge-management-api)
- [CI/CD API](#cicd-api)
    - [Moving update sets between instances](#moving-update-sets-between-instances)
- [User Role Inheritance API](#user-role-inheritance-api)
- [Invoke-SNOWRestMethod](#invoke-snowrestmethod)
- [All Functions](#all-functions)
  
# Authentication
PSSnow supports three ways to authenticate. In order of preference:

| Method | Recommended for | Notes |
|---|---|---|
| [OAuth client credentials](#oauth-client-credentials-recommended) | Scripts, scheduled tasks and pipelines | **Recommended.** No user password is sent or stored, tokens are short lived and renewed automatically |
| [OAuth password grant](#oauth-password-grant-legacy) | Existing integrations not yet migrated | Legacy. Deprecated by OAuth 2.1 and can be disabled on the instance |
| [Basic](#basic-authentication-not-recommended) | Quick tests on a personal developer instance only | Not recommended. ServiceNow is restricting inbound basic authentication |

Whichever method is used, the account needs the roles (and any ACLs) for the APIs and tables it works with, see [Roles for an integration user](#roles-for-an-integration-user).  
Please see [REST API security](https://docs.servicenow.com/csh?topicname=c_RESTAPI.html&version=latest) for more information.

## OAuth client credentials (recommended)
The client credentials grant is the ServiceNow recommended method for system to system integrations. The OAuth application authenticates as itself and runs as the user set on the application (the *OAuth Application User*), so no user password is involved.

```powershell
$ClientSecret = Read-Host -Prompt "Client secret" -AsSecureString
Set-SNOWAuth -Instance "InstanceName" -ClientID "<client id>" -ClientSecret $ClientSecret
```

An access token is requested straight away (so a misconfiguration fails at `Set-SNOWAuth`), kept in memory for the session and renewed automatically before it expires.

### Setting up the instance
Requires the `admin` (or `oauth_admin`) role. Available from the Washington DC release.

1. Create a dedicated integration user with only the roles it needs (see [Roles for an integration user](#roles-for-an-integration-user)). Tick *Web service access only* so the account cannot log in to the UI.
2. Enable the client credentials grant for inbound OAuth: create (or set) the system property `glide.oauth.inbound.client.credential.grant_type.enabled` with type `true | false` and value `true`. It is `false` by default.
3. Create the OAuth application. On Zurich and later use *System OAuth > Inbound Integrations > New integration > OAuth - Client credentials grant*, on earlier releases *System OAuth > Application Registry > Create an OAuth API endpoint for external clients*.
4. Set the *OAuth Application User* on the application to the integration user (on earlier releases you may need to add the field to the form).
5. Copy the client id and client secret.

## OAuth password grant (legacy)
The resource owner password credentials (ROPC) grant sends a username and password to get a token. OAuth 2.1 deprecates it, and ServiceNow's instance security hardening recommends turning it off with `glide.oauth.inbound.ropc.grant_type.disabled`. Use client credentials for new integrations.

```powershell
$Credential = Get-Credential
$ClientSecret = Read-Host -Prompt "Client secret" -AsSecureString
Set-SNOWAuth -Instance "InstanceName" -Credential $Credential -ClientID "<client id>" -ClientSecret $ClientSecret
```
Once the access token expires the refresh token is used to get a new one. If the refresh token has also expired, a new token is requested with the original credentials, so long running sessions do not need `Set-SNOWAuth` to be run again.  
On Zurich and later the OAuth application must allow the *Resource Owner Password Credentials* grant type.

## Basic authentication (not recommended)
Basic authentication sends the username and password with every request. ServiceNow is restricting inbound basic authentication (it can be blocked by the instance's REST API access policies), so only use it for quick tests against a personal developer instance.

```powershell
Set-SNOWAuth -Instance "InstanceName" -Credential (Get-Credential)
```

## Instance names and custom domains
`-Instance` accepts an instance name (`dev123456`), a host name or a URL, so instances on custom domains or other ServiceNow domains are supported:

```powershell
Set-SNOWAuth -Instance "itsm.company.com" -ClientID $ClientID -ClientSecret $ClientSecret
Set-SNOWAuth -Instance "https://acme.servicenowservices.com" -ClientID $ClientID -ClientSecret $ClientSecret
```

## Keeping secrets out of scripts
Do not put passwords or client secrets in scripts or source control. Store them in a vault and read them at run time, for example with [Microsoft.PowerShell.SecretManagement](https://learn.microsoft.com/powershell/utility-modules/secretmanagement/overview):

```powershell
#One off: Set-Secret -Name PSSnowClientSecret -Secret (Read-Host -AsSecureString)
Set-SNOWAuth -Instance "InstanceName" -ClientID $env:PSSNOW_CLIENT_ID -ClientSecret (Get-Secret -Name PSSnowClientSecret)
```
In CI/CD pipelines use the platform's secret store (e.g GitHub Actions secrets or Azure Key Vault) and convert the secret with `ConvertTo-SecureString -AsPlainText -Force` at run time.  
Grant the integration user the least privilege it needs, rotate the client secret regularly, and keep access token lifetimes short.

> ❕ Access token lifetimes should be no less than 5 minutes (by default they are 30 minutes). A token is renewed when it is within 3 minutes of expiring, to allow for long running calls.

## Roles for an integration user
Give the integration user only the roles for the APIs it uses. These were confirmed against a Zurich/Brazil personal developer instance:

| Commands | Role(s) |
|---|---|
| Table API reads and writes for incidents, problems, changes and tasks | `itil` |
| Users, groups and group members (`*-SNOWUser*`, `*-SNOWUserGroup*`), `Get-SNOWUserRoleInheritance` | `user_admin` |
| Service Catalog API (`*-SNOWSC*` cart, order, record producer, catalog lookups) | `catalog` (default for all users), `itil` for the requested item tables |
| Change Management API (`*-SNOWChange*`) | `sn_change_read` (read only), `itil` (create and update), `change_manager` (to approve) |
| CMDB Instance and CMDB Meta APIs (`*-SNOWCMDBInstance`, `*-SNOWCMDBRelation`, `Get-SNOWCMDBMeta`) | `itil` (`asset` alone is refused) |
| Identification and Reconciliation API (`Invoke-SNOWIdentifyReconcile`) | `itil` or `asset` |
| Import Set API (`New-SNOWImport`, `Get-SNOWImport`) | `import_transformer` |
| CI/CD API (`*-SNOWCICD*`) | `sn_cicd.sys_ci_automation` |
| Attachment API | The read/write access of the record the attachment is on |
| Email API (`Send-SNOWEmail`) | `email_api_send` |

Some operations need `admin` (or a custom ACL) on a default instance, even with the roles above:
- Deleting incidents and change tasks (`Remove-SNOWObject`, `Remove-SNOWChangeTask`) and changes through the Change Management API (`Remove-SNOWChange`)
- Creating generic `task` records (`New-SNOWTask`) and creating `sc_request`, `sc_req_item` and `sc_task` records directly with the Table API (order through the Service Catalog API instead)
- Updating RITM variables (`Set-SNOWRITMVariable`, the `sc_item_option` table, and `sc_multi_row_question_answer` for multi-row variable sets) and replacing a user photo (`Set-SNOWUserPhoto` deletes the existing photo)
- Sending email with `Send-SNOWEmail` (the `email_api_send` role alone was not enough on Zurich/Brazil)
- Creating update sets (`New-SNOWCICDUpdateSet`), and `Get-SNOWSCDeliveryAddress`

## Rate Limit Handling
By default rate limiting is not handled.  
Standard ServiceNow policies have limits applied on an hourly basis (not rolling).  
If a rate limit is hit, an error will be thrown to state that this has happened, the rule number for the policy violation, and the time until the rate limit will reset.  
  
If you wish for the module to automatically handle these (e.g wait until the reset and then retry the command), please use ```-HandleRateLimiting``` on the Set-SNOWAuth command, but please be aware this could cause the command to 'hang' for up to 60 minutes depending on which policy has been triggered.  

## Retries and errors
Transient failures (502, 503, 504) are retried automatically with a backoff (2, 4, 8 seconds).  
Timeouts and connection failures are also retried, except for POST requests, as the record may already have been created.  
The number of retries can be set with `-MaxRetries` on Set-SNOWAuth (default 3, 0 disables retries).

Errors include the message returned by ServiceNow, e.g `... ServiceNow: Operation Failed (ACL Exception Update Failed due to security constraints)`.  
Errors are non-terminating, so a failure for one record does not stop the rest of the pipeline, and nothing is returned for the failed record. Use `-ErrorAction Stop` (or try/catch with it) to stop on the first error. Each failed request adds one record to `-ErrorVariable`, reported against the command you called (e.g `SNOWWebRequestFailed,Set-SNOWUser`).

```powershell
try{
    $Users | Set-SNOWUser -active $false -ErrorAction Stop
}catch{
    Write-Warning "Stopped: $($_.Exception.Message)"
}
```

## Proxy Authentication
By default, the module will attempt to detect if there is a proxy being used for the instance (honouring any bypass list) and it will apply default credentials if none are supplied.  
Credentials can alternativly be provided to Set-SNOWAuth with the ```-ProxyCredential``` parameter.  
Or to bypass detection and provide a specific proxy address ```-ProxyURI``` can also be used.  

### Bypassing a proxy
There is also a ```-BypassDefaultProxy``` parameter which will ignore any system configured proxy.

> ⚠️ **This parameter is only available to PoweShell Core users**

### Bypassing a proxy on 5.1
Because the above switch is only available to Core users, you will need to apply the bypass to the machine config.  
This can be done in several places.  

For example on windows, Under 'Network & Internet \ Proxy'
We can add the bypass when modifying the proxy settings as shown below:  
![proxy_bypass](images/ProxyBypass.png)

Alternatively (and depending on how your proxy is configured) you can also use system environment variables as per this [MS article](https://docs.microsoft.com/en-us/dotnet/api/system.net.http.httpclient.defaultproxy?view=net-5.0)  
Please note using this method, it may be case sensitive.  
If in doubt, use lower case for the env variable names e.g 'no_proxy'.  
You will need to reboot for these settings to take effect.  


# Table API
The Table API is one of the most commonly used, it supports [CRUD](https://en.wikipedia.org/wiki/Create,_read,_update_and_delete) operations on any table within the platform.  

There are 4 core functions to use the Table API:
- [Get-SNOWObject](#get-snowobject)
- [Set-SNOWObject](#set-snowobject)
- [New-SNOWObject](#new-snowobject)
- [Remove-SNOWObject](#remove-snowobject)
  
All table functions are based on the above core functions and inherit the same basic parameters.  
They operate mostly the same way.  
They also have parameters mapped for properties in each respective table (for example, Get-SNOWUser has a -user_name parameter, amongst others).

Below I will cover each of these functions with examples, followed by a table specific function along side.

## Get-SNOWObject

### Direct record lookup
Every record in ServiceNow has a unique identifier called a sys_id, this can be used to lookup objects directly:

```powershell
Get-SNOWObject -Table "sys_user" -Sys_ID "7dad954b47a12110d3e5fa8bd36d43a8"
OR
Get-SNOWUser -Sys_ID "7dad954b47a12110d3e5fa8bd36d43a8"
```

### Queries
I would recommend familiarizing with the [query operators](https://docs.servicenow.com/csh?topicname=r_OpAvailableFiltersQueries.html&version=latest) in servicenow before proceeding.

```powershell
Get-SNOWObject -Table "sys_user" -Query "active=true^ORDERBYsys_updated_on"
OR
Get-SNOWUser -Query "active=true^ORDERBYDESCsys_updated_on"
```

Alternatively queries can be copy pasted straight from the GUI into any `Get-SNOW*` command:

![copy_paste_queries](images/copy_paste_queries.gif)

### Display values & reference links
Returned objects often contain referenced fields which by default will have two values, a link to the object and the sys_id value.

Rather than looking up that object to find out it's display name `-DisplayValue true` can be provided.  
Using this in tandem with `-ExcludeReferenceLinks` will also flatten the object and only return the display value.

Example:

```powershell
Get-SNOWUser -Limit 1 -DisplayValue true -ExcludeReferenceLinks
```
Possible values for `-DisplayValue` are 'true', 'false' (default) & 'all'

### Fields & Dot walking
The `-Fields` parameter can be used to lessen the burden on each call made.  
If you are retrieving an entire table but only need to know a few values you could do the following to make faster calls:

```powershell
Get-SNOWUser -Query "active=true" -Fields @('sys_id','user_name','email')
```

Dot walking can also ease the burden and save from making additional calls:

```powershell

$GetSNOWUser = @{
    Query = "user_name=billie.cowley"
    Fields = @(
        'sys_id'       
        'email'
        'manager'
        'manager.email'    
    )
    ExcludeReferenceLinks = $true
}
Get-SNOWUser @GetSNOWUser

# Returns:
sys_id        : 02826bf03710200044e0bfc8bcbe5d88
manager.email : krystle.stika@example.com
manager       : 02826bf03710200044e0bfc8bcbe5d7f
email         : billie.cowley@example.com
```

> ❕ Please note that dot-walking can is only supported by GET cmdlets. Servicenow does not support this action on SET commands.

### Pagination
All get commands will automatically paginate calls so that requests do not time out.  
By default 1000 records are returned in each request, until there are no more records left to fetch (pagination stops when ServiceNow no longer returns a `next` link, or the `X-Total-Count` is reached).  
Each `Get-SNOW*` command has both `-limit` and `-offset` which will allow pagination to be controlled manually if this is needed.  
Lookups by `-Sys_ID` or `-Number` are always a single call.

The page size can be changed for the session with `Set-SNOWPagination`:

```powershell
Set-SNOWPagination -Limit 2000
```

ServiceNow applies `sysparm_limit` before it removes the records the user cannot read (ACLs), so a page can hold fewer records than requested. Get commands carry on requesting pages until the `-Limit` is reached or there are no more records, so `-Limit 120` returns 120 records when there are at least 120 the user can read. The Aggregate API (`Get-SNOWStatistic -Count`) counts records the user cannot read as well.

A very large page can be cut short by the instance, leaving a response that cannot be read as JSON. When that happens the page is requested again at half the size (down to 100 records) with a warning; if you see the warning, lower the page size with `Set-SNOWPagination`.

### Combining queries and parameters
Field parameters on table specific commands (e.g `-active`, `-state`) can be combined with `-Query`. They are sent as name-value pairs alongside the encoded query, so display values work (e.g `-state Closed`, where an encoded query needs the stored value `state=7`):

```powershell
Get-SNOWIncident -Query "priority<=2^category=network" -active $false
```

## Set-SNOWObject
`Set-SNOW*` Commands require a `-sys_id` to indicate which record to modify. This value can be piped by property name.  
If using `Set-SNOWObject` a `-table` must also be provided if the object is not being piped.

```powershell
$user = Get-SNOWObject -table "sys_user" -query "user_name=bruce.wayne"
$user | Set-SNOWObject -Properties @{middle_name="Thomas"}
OR
$user = Get-SNOWUser -user_name "bruce.wayne"
$user | Set-SNOWUser -middle_name "Thomas"
```

`-Properties` can be used on any `Set-SNOW` table command if the required properties are not present as parameters.
For example:
```powershell
$user | Set-SNOWUser -Properties @{city="Gotham"} -PassThru
```

### Encrypted fields
To set the value of an encrypted field `-InputDisplayValue` must be used.  
This will need to be manually applied while using `Set-SNOWObject`.  
For `Set-SNOWUser` it is automatically applied on the password field.

## New-SNOWObject

```powershell
$UserProperties = @{
    user_name = "Edward.Nigma"
    first_name = "Edward"
    last_name = "Nigma"
    middle_name = "Riddler"
    email = "Riddler@LegionOfDoom.com"
}
$NewUser = New-SNOWObject -Table "sys_user" -Properties $UserProperties -PassThru

OR

$UserProperties = @{
    user_name = "Edward.Nigma"
    first_name = "Edward"
    last_name = "Nigma"
    middle_name = "Riddler"
    email = "Riddler@LegionOfDoom.com"
    photo = "C:\Temp\TheRiddler.jpg"
}
$NewUser = New-SNOWUser @UserProperties -PassThru -Verbose
```

In the example above, `New-SNOWObject` only performs the basic 'create' action, this can be limited in some respects.  
New-SNOWUser on the other hand has been developed with quality of life improvements.  
In this case, the `photo` param makes a second call to attach the photo to the new user object after it has been created.

### Encrypted fields
To set the value of an encrypted field `-InputDisplayValue` must be used.

## Remove-SNOWObject
The majority of returned table objects, contain both a unique identifier (sys_id) and table name (sys_class_name) as part of their properties.  
To remove any object with these properties it can be piped as follows:
```powershell
$NewUser | Remove-SNOWObject
```
Alternatively objects can be removed directly with the table name and sys_id:
```powershell
Remove-SNOWObject -table "sys_user" -sys_id 7dad954b47a12110d3e5fa8bd36d43a8
```

> ❕ If a returned object does not have a sys_class_name there will be an accompanied `Remove-SNOW*` command specifically for that type of object.

# RITM Variables
> Please note, to use Get-SNOWRITMVariableSet you will need read access to the following tables:  
> sc_req_item, sc_item_option_mtom, sc_item_option, sc_item_option_new  
> It is possible to make a call without the correct permissions; specific fields may be omitted from the response and there may not be any errors.

You may use the service catalog quite a lot, the questions and values filled out by users on a catalog form are saved into separate tables from the RITM itself.  
As such there's a separate command to make retrieval of these variables much easier.  
This command will get all the variables associated to a single RITM.

```powershell
$RITM = Get-SNOWRITM -number RITM0010001
$RITM | Get-SNOWRITMVariableSet
OR
Get-SNOWRITMVariableSet -number RITM0010001
```

You can also set RITM variables in a similar manor:

```powershell
$RITM | Set-SNOWRITMVariable -Name "business_purpose" -Value "Test Value"
```

Multi-row variable sets can be included with `-IncludeMultiRow`, each is returned as an array of row objects:

```powershell
(Get-SNOWRITMVariableSet -number RITM0010001 -IncludeMultiRow).server_list | Format-Table
```

Variable names are not unique across variable sets, if a name is repeated the duplicates are returned with a suffix (e.g `requested_for_2`).

A multi-row variable set is set by its internal name, `-Value` takes all of its rows and replaces the existing rows. Rows can be hashtables, the row objects returned by `-IncludeMultiRow` or a JSON array:

```powershell
#Change one row, keeping the others
$Rows = (Get-SNOWRITMVariableSet -number RITM0010001 -IncludeMultiRow).server_list
$Rows[0].ip = "10.0.0.5"
Set-SNOWRITMVariable -Number RITM0010001 -Name "server_list" -Value $Rows

#Replace all rows
Set-SNOWRITMVariable -Number RITM0010001 -Name "server_list" -Value @(
    @{ server = "lnx01"; ip = "10.0.0.1" }
    @{ server = "lnx02"; ip = "10.0.0.2" }
)
Set-SNOWRITMVariable -Number RITM0010001 -Name "server_list" -Value '[{"server":"lnx01","ip":"10.0.0.1"}]'

#Remove all rows
Set-SNOWRITMVariable -Number RITM0010001 -Name "server_list" -Value @()
```

- The columns of a multi-row variable set cannot be set on their own (e.g `-Name ip`), this writes an error. Set the whole variable set instead.
- Columns left out of a row are saved as empty. A column name that is not in the variable set writes an error and nothing is changed.
- The new rows are added before the existing rows are removed, so if adding a row fails the existing rows are kept.
- Values are saved as text, as the catalog saves them: reference columns take a sys_id, checkboxes take `true` or `false`.

Please see function get-help examples for more.

# Approvals
Approvals are records in the sysapproval_approver table. They are usually created by a flow or workflow, but approvers can be added, decisions changed and approvals removed directly:
```powershell
$RITM = Get-SNOWSCRequestedItem -number "RITM0010001"
$Approver = Get-SNOWUser -user_name "abel.tuter"

#Add an approver
$Approval = New-SNOWApprover -sysapproval $RITM.sys_id -approver $Approver.sys_id -source_table "sc_req_item" -state "requested" -PassThru

#List the approvals on the requested item
Get-SNOWApprover -sysapproval $RITM.sys_id -DisplayValue true | Select-Object approver, state

#Approve, reject or change a decision (comments are added to the approval's activity)
Set-SNOWApprover -Sys_ID $Approval.sys_id -state "approved" -comments "Budget confirmed"
Set-SNOWApprover -Sys_ID $Approval.sys_id -state "rejected" -comments "A spare laptop is available"

#Remove an approval
Remove-SNOWApprover -Sys_ID $Approval.sys_id
```

### Things to know
- The approver of an existing approval cannot be changed: ServiceNow ignores changes to `approver` and `sysapproval` after the approval is created, without an error. To reassign an approval, remove it and add a new one.
- Out of the box, ServiceNow only lets `approver` and `sysapproval` be set for a request, requested item, catalog task, change request or standard change proposal. For any other task (e.g an incident) the approval is created with both fields empty; `New-SNOWApprover -PassThru` writes a warning when that happens.
- `-sysapproval` is required by `New-SNOWApprover`. `document_id` cannot be set through the Table API (its write ACL needs the maint role).
- Adding or approving an approval does not change the task's own `approval` field or start its flow or workflow: whether the task moves on depends on how it is processed.
- For change requests, `Set-SNOWChangeApproval` (Change Management API) approves or rejects the change as the current user.

# Attachment API
Please see the below example to upload an attachment, this can be applied to any table command that supports attachments:
```powershell
Get-SNOWUser -user_name "Bruce.Wayne" | New-SNOWAttachment -File "C:\temp\BatmanEnemies.csv"
```

Attachments can also be retrieved a simmilar way:
```powershell
Get-SNOWUser -user_name "Bruce.Wayne" | Get-SNOWAttachment -PassThru
```
Omitting `-PassThru` will return the attachment record, but not the attachment itself.  
While adding `-PassThru` will add the content into another property with the returned object.  
Text, JSON and XML attachments are returned as text, anything else (images, PDFs, archives etc.) as a byte array, which can be saved with `[System.IO.File]::WriteAllBytes()`.  

Alternatively if you wish to download the attachment directly to a file you can use the following:

```powershell
$User | Get-SNOWAttachment -OutputDestination "c:\super_secret_docs\" -Force
```
This will save the file into the destination folder with the original filename.   
Appending `-Force` will create the directory if it does not already exist.

If you wish to download the file and save with a different filename the following syntax can be used:
```powershell
$User | Get-SNOWAttachment -OutputDestination "c:\super_secret_docs\" -OutputFilename "Enemies.csv"
```

Uploading user photos is a similar process, however unlike regular attachments they are hidden.  
Due to this there's a separate function:

```powershell
$User | Set-SNOWUserPhoto -Filepath "C:\temp\Bruce.jpg"
```

Hidden attachments can still be seen using the `-DisregardSourceTable` parameter:

```powershell
$User | Get-SNOWAttachment -DisregardSourceTable | Remove-SNOWAttachment
```

Attachments can be renamed, and attributes (key value pairs such as alt text) added, updated and removed:

```powershell
$Attachment = Get-SNOWIncident -number "INC0010001" | Get-SNOWAttachment | Where-Object file_name -eq "image.png"
$Attachment | Rename-SNOWAttachment -NewName "network-diagram.png"
$Attachment | New-SNOWAttachmentAttribute -Key "alt_text" -Value "Network diagram of the London office"
$Attachment | Get-SNOWAttachmentAttribute | Set-SNOWAttachmentAttribute -Value "Network diagram of the Leeds office"
$Attachment | Remove-SNOWAttachmentAttribute -Key "alt_text"
```


# Batch API
The Batch API allows sending multiple requests but within the same call, reducing the overhead.  
All New-SNOW*, Set-SNOW* and Remove-SNOW* table commands in this module are supported.  
Set-SNOWUserPhoto, New-SNOWAttachment and New-SNOWImport are also supported.  
The scriptblock runs in your own scope (so local variables can be used), supported commands are batched and any other commands (e.g Get-SNOW*) run as normal.  

Lets say as an example, we want to update all user email addresses based on first and last names.  
In my test instance I have 621 users.  
We could use `Set-SNOWUser` in a loop, and I tried this, but gave up after waiting 43 seconds to only get to the 50th user.

Now lets introduce `Invoke-SNOWBatch`, we can take the same code, and just wrap it with this command:

```powershell
$Users = Get-SNOWUser

Invoke-SNOWBatch -Scriptblock {
    ForEach ($User in $Users){
        $User | Set-SNOWUser -Email "$($User.first_name).$($User.last_name)@CompanyEmail.com"
    }
} -Parallel
```
Timing the above took only 8 seconds and made only 5 calls to the API.  
(The default setting is 150 items per batch, however this can be adjusted with `-BatchSize`)

Failed requests within a batch (status 400 or above) are written as errors, and requests ServiceNow could not process in time (`unserviced_requests`) are resubmitted automatically (`-MaxRetries`, default 2).

Things to know:
- ServiceNow limits the output of one batch call to about 10MB. The request that crosses the limit fails with "Max output size reached" and the requests after it are resubmitted, so large responses (e.g attachments, or `-PassThru` on many records) are better sent in smaller batches with `-BatchSize`.

Note:  
`-parallel` uses a bundled [Invoke-Parallel](https://github.com/RamblingCookieMonster/PowerShell/blob/master/Invoke-Parallel.ps1) all credit on that goes to [RamblingCookieMonster](https://github.com/RamblingCookieMonster)  

# Import API
Use the Import Set API rather than the Table API when data should go through a transform map: coalescing (updating existing records rather than creating duplicates), field mapping and transform scripts are applied as they are for imports in the platform.  
Staging tables are often used as a way for importing data and creating transform maps into other tables.  
As an example, I have a CSV with 10 fictional movies and their key properties.  
In servicenow I have a  staging table, or import table called 'u_moviesimport' with a transform map which loads that data into a table with different column headings called 'u_custom_demo_table':

```powershell
$Movies = import-csv -Path "C:\temp\movies.csv"
$Imports = ForEach($Movie in $Movies){
    $MovieProperties = @{
        u_title = $Movie."Movie Title"
        u_director = $Movie.Director
        u_actor = $Movie."Lead Actor"
        u_genre = $Movie.Genre
    }
    New-SNOWImport -table "u_moviesimport" -properties $MovieProperties
}
$Imports.result | Group-Object status | Select Count, Name

# OUTPUT:
Count Name
----- ----
    2 inserted
```

`New-SNOWImport` also supports the batching method shown above.

Multiple records can also be sent in a single call with `-Records` (insertMultiple). Transforms for these run asynchronously by default:

```powershell
$Records = Import-Csv -Path "C:\temp\movies.csv" | ForEach-Object {
    @{ "Title" = $_."Movie Title"; "Director" = $_.Director }
}
New-SNOWImport -Table "u_moviesimport" -Records $Records
```

The transform result for a staging record can be checked with `Get-SNOWImport -Table "u_moviesimport" -Sys_ID "<staging record sys_id>"`.

Things to know:
- `-Records` (insertMultiple) keys are column labels by default (e.g `"User ID"` rather than `user_id`), set in the staging table's Insert Multiple record (sys_rest_insert_multiple). Fields that do not match are skipped without an error.
- `-Records` transforms run asynchronously, the response only says the records were loaded. ServiceNow's "Import Set Transformer" scheduled job transforms loaded import sets about once a minute, check progress with `Get-SNOWObject -Table sys_import_set -Sys_ID $Import.import_set_id -Fields state` (loaded, processed). If import sets stay "Loaded", check the job is not stuck in Running (System Scheduler > Scheduled Jobs).
- The transform map decides which fields identify a record (coalesce). For example the demo `imp_user` User transform coalesces on email, so records without one fail with "coalesce values not present".
- `-MultiImportSetID` (the `multi_import_set_id` of an earlier response) adds the records to that multi import set, `-RunAfter` (an `import_set_id`) transforms them after that import set completes.

# ServiceCatalog API
There are many benefits of creating a request via the service catalog API, rather than say, just creating a request via the table API.  
For one, if you do it via the table API, you would have to create the request, requested item, any tasks that should be generated, set all the properties, assignment group and so on.  
Creating the same type of request via the service catalog however, would be just like a user logging that request through the portal, any workflows in the background will trigger normally, request, requested items, tasks will all spawn automatically as they normally would do.  
  
In this example, I'm opening a whitelist ip firewall request.  
The `-sys_id` provided to `New-SNOWSCCartItem` can be obtained by navigating to the desired catalog form in your web browser and copying the sys_id from the URL.  

```powershell
New-SNOWSCCartItem -Sys_ID "e91336da4fff0200086eeed18110c7a3" -Properties @{
    primary_contact  = "a8f98bb0eb32010045e1a5115206fe3a"
    cost_center      = "a581ab703710200044e0bfc8bcbe5de8"
    ip_range         = "127.0.0.1"
    business_purpose = "testing"
} -Checkout -PassThru
```

Other examples to interact with the service catalog cart:

```powershell
#View the cart
Get-SNOWSCCart

#Checkout the cart
Invoke-SNOWSCCart -Checkout -PassThru

#Empty the cart
Invoke-SNOWSCCart -Empty

#Submit the cart (works with both one-step and two-step checkout)
Invoke-SNOWSCCart -SubmitOrder -PassThru

#Change the quantity of, or remove, an item in the cart
(Get-SNOWSCCart).items | Select-Object -First 1 | Set-SNOWSCCartItem -Quantity 2
(Get-SNOWSCCart).items | Select-Object -First 1 | Remove-SNOWSCCartItem
```

Catalogs, categories and items (including their variables) can be browsed, and items ordered directly without the cart:

```powershell
#Find an item and inspect its variables
$Item = Get-SNOWSCCatalogItem -Text "Standard Laptop" -Limit 1
(Get-SNOWSCCatalogItem -Sys_ID $Item.sys_id).variables | Select-Object name, label, mandatory

#Order it immediately
New-SNOWSCOrder -Sys_ID $Item.sys_id -Properties @{business_purpose = "New starter"} -PassThru

#Check who the item can be ordered on behalf of, and get a user's delivery address
(Get-SNOWSCInvalidDelegatedUser -Sys_ID $Item.sys_id -User "<user sys_id>","<user sys_id>").invalidUsers
Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWSCDeliveryAddress
Test-SNOWSCItemDelegation -Sys_ID $Item.sys_id -User "62826bf03710200044e0bfc8bcbe5df1"

#Get the display value of a variable value, e.g the name of a referenced user
Get-SNOWSCVariableDisplayValue -Sys_ID "2a3947a10a0a020e007f12648f8790c0" -Value "62826bf03710200044e0bfc8bcbe5df1"

#Wishlist
New-SNOWSCWishlistItem -Sys_ID $Item.sys_id
Get-SNOWSCWishlist

#Submit a record producer (e.g create an incident)
Invoke-SNOWSCRecordProducer -Sys_ID "<record producer sys_id>" -Properties @{urgency = "2"; comments = "Printer offline"} -PassThru
```

Ordering from an order guide takes three steps. The guide's variables are submitted to find the items it selects, those items (all of them, with any mandatory variables) are added to the cart, then the cart is submitted:

```powershell
$Guide = "<order guide sys_id>"
$GuideItems = Get-SNOWSCOrderGuideItem -Sys_ID $Guide -Properties @{position = "developer"}
#Mandatory variables of each item
$GuideItems | Select-Object name, @{ n = 'mandatory'; e = { ($_.variables | Where-Object mandatory).name } }

$Items = $GuideItems | ForEach-Object {
    @{ sys_id = $_.sys_id; sysparm_quantity = 1; variables = @{} } #add each item's mandatory variables here
}
Invoke-SNOWSCOrderGuide -Sys_ID $Guide -Items $Items
Invoke-SNOWSCCart -SubmitOrder -PassThru
```

Things to know:
- Wishlists only work for catalogs with `enable_wish_list` set (Service Catalog > Catalogs), otherwise ServiceNow returns "Item cannot be added to Wish List".
- `Remove-SNOWSCCartItem` also removes wishlist items (they are cart items in a separate cart).
- ServiceNow blocks two variable sets on one item from sharing a variable name (the "Check for same name variables" business rule).
- `Get-SNOWSCCatalogItem -Type` only filters on `record_producer` and `order_guide`.

# CMDB Instance API
The CMDB Instance API creates and updates CIs through identification and reconciliation, so duplicates are avoided and the discovery source is recorded.  
`-Source` must be a valid choice for the discovery_source field (e.g ServiceNow).

```powershell
#List CIs in a class
Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Query "nameSTARTSWITHlnx" -Limit 10

#Get a CI with its relations
Get-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "<sys_id>"

#Create / update
New-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Source "ServiceNow" -Attributes @{name = "lnx01"; ip_address = "10.0.0.1"} -PassThru
Set-SNOWCMDBInstance -ClassName "cmdb_ci_linux_server" -Sys_ID "<sys_id>" -Source "ServiceNow" -Attributes @{ram = "16384"}

#Relations
New-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "<sys_id>" -Source "ServiceNow" -OutboundRelations @{target = "<ci sys_id>"; type = "<cmdb_rel_type sys_id>"}
Remove-SNOWCMDBRelation -ClassName "cmdb_ci_linux_server" -Sys_ID "<sys_id>" -Relation_Sys_ID "<cmdb_rel_ci sys_id>"

#Class metadata (attributes, identification and relationship rules)
(Get-SNOWCMDBMeta -ClassName "cmdb_ci_linux_server").attributes | Select-Object element, label
```

`Set-SNOWCMDBInstance` updates only the attributes provided, use `-Replace` for a full update (PUT).

# Identification and Reconciliation API
Sends CIs (and their relations) through the Identification and Reconciliation engine, which matches existing CIs to avoid duplicates and only accepts data from authorized sources.  
`-Simulate` shows what would happen (insert/update) without committing anything.

```powershell
$Items = @(
    @{ className = "cmdb_ci_linux_server"; values = @{ name = "lnx01"; serial_number = "ABC123" } }
    @{ className = "cmdb_ci_app_server_tomcat"; values = @{ name = "tomcat@lnx01"; install_directory = "/opt/tomcat"; tcp_port = "8080" } }
)
$Relations = @( @{ parent = 1; child = 0; type = "Runs on::Runs" } )

(Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Relations $Relations -Simulate).items | Select-Object className, operation
Invoke-SNOWIdentifyReconcile -DataSource "ServiceNow" -Items $Items -Relations $Relations
```
The enhanced options (`-PartialPayloads`, `-PartialCommits`, `-DeduplicatePayloads`, `-GenerateSummary`) use the enhanced endpoint.

# Change Management API
The Change Management API is change model and type aware (normal, emergency, standard), and covers approvals, CIs, conflicts and scheduling.  
`Get-SNOWChangeRequest` / `New-SNOWChangeRequest` etc. still query the change_request table directly.

```powershell
#Create changes (Get-SNOWChangeModel lists the available change models)
$Change = New-SNOWChange -Type Normal -Properties @{ short_description = "Upgrade database" } -PassThru
Get-SNOWChangeModel | Select-Object name, sys_id
New-SNOWChange -Model "Normal" -Properties @{ short_description = "Upgrade database" }
$Template = Get-SNOWStandardChangeTemplate -TextSearch "reboot" | Select-Object -First 1
New-SNOWChange -StandardTemplate $Template.sys_id -Properties @{ short_description = "Reboot lnx01" }

#Query and update
Get-SNOWChange -Type Emergency -Query "active=true"
Get-SNOWChange -Query "number=CHG0030001" | Set-SNOWChange -Properties @{ work_notes = "Updated" }
Get-SNOWChangeState -Sys_ID $Change.sys_id

#CIs, impacted services and risk
Add-SNOWChangeCI -Sys_ID $Change.sys_id -AssociationType Affected -CI "<ci sys_id>" -RefreshImpactedServices -Wait
Get-SNOWChangeCI -Sys_ID $Change.sys_id -AssociationType Impacted
Update-SNOWChangeImpactedService -Sys_ID $Change.sys_id -Wait
Update-SNOWChangeRisk -Sys_ID "<standard change sys_id>"    #standard changes only

#Conflicts and approvals
Start-SNOWChangeConflictCheck -Sys_ID $Change.sys_id
(Get-SNOWChangeConflict -Sys_ID $Change.sys_id).conflicts
Stop-SNOWChangeConflictCheck -Sys_ID $Change.sys_id      #cancels a running check
Set-SNOWChangeApproval -Sys_ID $Change.sys_id -State Rejected -Comments "Backout plan missing"

#Scheduling
Get-SNOWChangeSchedule -Sys_ID $Change.sys_id -Wait
Set-SNOWChangeSchedule -Sys_ID $Change.sys_id -DurationSeconds 7200 -Wait

#Removing changes and change tasks (requires change_manager or admin)
Remove-SNOWChangeTask -Sys_ID "<change_task sys_id>"
Remove-SNOWChange -Sys_ID $Change.sys_id
```

Fields are returned as values by default, use `-DisplayValue true` for display values or `-DisplayValue all` for both.  
CI association, scheduling and impacted service refreshes run asynchronously in ServiceNow, `-Wait` waits for the result (or pipe the returned worker into `Get-SNOWChangeWorker -Wait`).

# Email API
Requires the email_api_send role.

```powershell
Send-SNOWEmail -To "bruce.wayne@example.com" -Subject "Maintenance tonight" -Body "Servers will be patched at 22:00"

#Associate the email with a record so it shows in the activity stream
Get-SNOWIncident -number "INC0010001" | Send-SNOWEmail -To "user@example.com" -Subject "Update" -Body "<b>Resolved</b>" -BodyAsHtml -PassThru | Get-SNOWEmail
```

# Knowledge Management API
Reads articles as users see them in the knowledge portal (search, featured and most viewed lists, the rendered article content and attachments), taking knowledge base and user criteria permissions into account. Use the Table API (`Get-SNOWObject -Table kb_knowledge`) to read or update the article records themselves.  
Requires the Knowledge API (sn_km_api) plugin.

```powershell
Get-SNOWKnowledgeArticle -Search "vpn" -Filter "workflow_state=published" -Limit 5
Get-SNOWKnowledgeArticle -Featured
Get-SNOWKnowledgeArticle -MostViewed -Limit 10

#Full article content and attachments
$Article = Get-SNOWKnowledgeArticle -Article "KB0010001"
$Article.content
$Article.attachments | Get-SNOWKnowledgeArticleAttachment -Article $Article.sys_id -OutFile { "C:\temp\$($_.file_name)" }
```

Things to know:
- Search only returns published articles, drafts are left out.
- `attachments` is only filled in when the article's Display attachments field (`display_attachments`) is true.

# CI/CD API
For deployment pipelines (Azure DevOps, GitHub Actions, Jenkins etc.). Requires the sn_cicd.sys_ci_automation or admin role, and the CICD REST API plugin (com.glide.continuousdelivery) for update sets.
Operations run asynchronously in ServiceNow and return a progress id, pipe the response into `Get-SNOWCICDProgress -Wait` to wait for them to finish. Failed operations are written as errors.

```powershell
#Applications from the application repository
Publish-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3" -DevNotes "Approval fixes" | Get-SNOWCICDProgress -Wait
$Install = Install-SNOWCICDApp -Scope "x_acme_app" -Version "1.0.3"
$Install | Get-SNOWCICDProgress -Wait
Undo-SNOWCICDApp -Scope "x_acme_app" -Version $Install.rollback_version

#Batch install applications and plugins
$Batch = Install-SNOWCICDBatch -Name "Release 42" -Package @(
    @{ id = "90eb8d3a1b1e1010e2ad6283cc4bcbd5"; type = "application"; requested_version = "1.0.3" }
    @{ id = "com.glide.continuousdelivery"; type = "plugin" }
)
$Batch | Get-SNOWCICDProgress -Wait | Get-SNOWCICDBatchResult
$Batch | Undo-SNOWCICDBatch

#Plugins
Enable-SNOWCICDPlugin -ID "com.servicenow_now_calendar" | Get-SNOWCICDProgress -Wait

#Source control
$GitCredential = (Get-SNOWObject -Table basic_auth_credentials -Query "name=GitHub acme" -Fields sys_id).sys_id #Git username and personal access token, with read and write access
Import-SNOWCICDApp -RepoUrl "https://github.com/acme/x_acme_app.git" -Branch "main" -CredentialSysID $GitCredential | Get-SNOWCICDProgress -Wait
Sync-SNOWCICDSourceControl -Scope "x_acme_app" -Branch "release/1.1" | Get-SNOWCICDProgress -Wait

#Automated tests, failing the pipeline if any tests fail
$Results = Start-SNOWCICDTestSuite -Name "Smoke tests" | Get-SNOWCICDProgress -Wait -TimeoutSeconds 1800 | Get-SNOWCICDTestSuiteResult
if($Results.rolledup_test_failure_count -gt 0){ throw "$($Results.rolledup_test_failure_count) tests failed" }

#Instance scans (scans use -InstanceScan to track progress)
Start-SNOWCICDInstanceScan -Full | Get-SNOWCICDProgress -InstanceScan -Wait -TimeoutSeconds 3600

#Update sets: create, retrieve from another instance, preview, commit and back out (see Moving update sets between instances below)
New-SNOWCICDUpdateSet -Name "CHG0040007 - Approvals" -Scope "global"
Receive-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae" -SourceSysID "4bc2a2a59d811e10f877036c70ae59c5" | Get-SNOWCICDProgress -Wait
Test-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
Install-SNOWCICDUpdateSet -Sys_ID "4ee89999c9e19e10f877184664aecd42" | Get-SNOWCICDProgress -Wait
Undo-SNOWCICDUpdateSet -Sys_ID "73dd24e39dcd1e10f877036c70ae59ae"
```

Rollbacks and back outs ask for confirmation, use `-Confirm:$false` in unattended pipelines.

Things to know:
- Running automated tests through the API needs the `sn_atf.schedule.enabled` system property, and ServiceNow only accepts it once `sn_atf.runner.enabled` is true, so set that one first.
- `Install-SNOWCICDApp` also installs ServiceNow Store applications, not only applications from the company's application repository.
- The first install of an application cannot be rolled back with `Undo-SNOWCICDApp`, only an upgrade (use the `rollback_version` returned by the install).
- A full instance scan takes longer than the 600 second default of `Get-SNOWCICDProgress -TimeoutSeconds`.

## Moving update sets between instances
Promotes customisations from one instance to another (for example dev → test → prod) without exporting and importing XML by hand. It does the same as the **Retrieved Update Sets** page in ServiceNow, so it can run unattended in a release pipeline, with the preview acting as a gate before anything is committed.

The commands run against the **target** instance (the one receiving the changes), which pulls the update set from the **source**. PSSnow holds one connection at a time, so use `Set-SNOWAuth` to switch between them.

Requirements
- The CICD REST API plugin (com.glide.continuousdelivery) on the target, and the sn_cicd.sys_ci_automation (or admin) role for the account PSSnow uses on the target.
- An admin account on the source, saved on the target in an update source record (`sys_update_set_source`). ServiceNow uses it to read the update set from the source.
- The update set must be **Complete** on the source.

### 1. Register the source instance (once)
```powershell
Set-SNOWAuth -Instance "acmetest" -ClientID $env:PSSNOW_CLIENT_ID -ClientSecret (Get-Secret -Name PSSnowTestSecret)

#The password is an encrypted field, so it has to be sent with -InputDisplayValue
$Source = New-SNOWObject -Table sys_update_set_source -InputDisplayValue -PassThru -Properties @{
    name     = "Dev"
    url      = "https://acmedev.service-now.com"
    username = "svc_updateset"
    password = (Get-Secret -Name AcmeDevUpdateSet -AsPlainText)
    type     = "dev"
    active   = "true"
}
#ServiceNow checks the connection when the record is saved, instance_id is filled in when it succeeds
$Source.instance_id

#Later runs can look it up instead
$Source = Get-SNOWObject -Table sys_update_set_source -Query "name=Dev" -Fields sys_id,instance_id
```

### 2. Find the update set on the source and mark it complete
```powershell
Set-SNOWAuth -Instance "acmedev" -ClientID $env:PSSNOW_CLIENT_ID -ClientSecret (Get-Secret -Name PSSnowDevSecret)
$UpdateSet = Get-SNOWObject -Table sys_update_set -Query "name=CHG0040007 - Approvals" -Fields sys_id,name,state
Set-SNOWObject -Table sys_update_set -Sys_ID $UpdateSet.sys_id -Properties @{ state = "complete" }
```
This step is often done by the developer when they finish the work.

### 3. Retrieve, preview and commit on the target
Each step returns a CI/CD progress object. The result of a retrieve includes `remote_update_set_id` (the retrieved copy) and the result of a commit includes `local_update_set_id` (the committed update set), so they can be piped straight into the next command.
```powershell
Set-SNOWAuth -Instance "acmetest" -ClientID $env:PSSNOW_CLIENT_ID -ClientSecret (Get-Secret -Name PSSnowTestSecret)

#-CleanupRetrieved replaces a copy retrieved earlier (e.g after more changes on the source)
$Retrieved = Receive-SNOWCICDUpdateSet -Sys_ID $UpdateSet.sys_id -SourceSysID $Source.sys_id -CleanupRetrieved | Get-SNOWCICDProgress -Wait

#Preview. A preview with problems is reported as an error
$Preview = $Retrieved | Test-SNOWCICDUpdateSet | Get-SNOWCICDProgress -Wait -ErrorAction SilentlyContinue
if($Preview.status -ne "2"){
    Get-SNOWObject -Table sys_update_preview_problem -Query "remote_update_set=$($Retrieved.remote_update_set_id)^statusISEMPTY" -Fields type,description,missing_item
    throw "Preview problems found: $($Preview.status_message)"
}

#Commit
$Commit = $Retrieved | Install-SNOWCICDUpdateSet | Get-SNOWCICDProgress -Wait
$Commit.local_update_set_id
```
`-SourceInstanceID $Source.instance_id` can be used instead of `-SourceSysID`, and `Receive-SNOWCICDUpdateSet -AutoPreview` previews as part of the retrieve.

To commit several update sets in one operation, in the order given:
```powershell
Install-SNOWCICDUpdateSet -Sys_ID $Retrieved1.remote_update_set_id, $Retrieved2.remote_update_set_id | Get-SNOWCICDProgress -Wait
```

### Preview problems
A typical problem is a collision, "Found a local update that is newer than this one", when a record was changed on the target after the version being imported was made. While a problem is open, a commit is refused with *409 The remote update set has unresolved preview problems*. There are two ways forward:
- Resolve each problem in ServiceNow (**Accept remote update** or **Skip remote update** on the update set's preview problems), then run the commit again. These actions cannot be done through the Table API, changing the problem's `status` field has no effect.
- Commit anyway with `Install-SNOWCICDUpdateSet -Force`. Every update in the update set is applied, **overwriting** the newer changes on the target, so only use it when the source should win.

### Backing out
```powershell
$Commit | Undo-SNOWCICDUpdateSet -Confirm:$false | Get-SNOWCICDProgress -Wait
```
Back out update sets in the reverse order they were committed. A back out fails with "Found 1 problem. Fix the problem and try the back out process again" if a record it would restore has been changed on the target since the commit, resolve that in ServiceNow on the local update set. `-KeepInstalls` keeps any batch installs that were made when the update set was committed.

# User Role Inheritance API
Requires the user_admin role.

```powershell
#Roles granted directly or through other roles (from_role) and through groups (from_group)
Get-SNOWUser -user_name "bruce.wayne" | Get-SNOWUserRoleInheritance
```

# Invoke-SNOWRestMethod
This function is a sort of generic replacement/wrapper to Invoke-RestMethod. 
It's purpose is just to leverage the authentication set with Set-SNOWAuth to make REST calls to other API's in ServiceNow that may not yet be supported by this module.

```powershell
#Example GET command
$Response = Invoke-SNOWRestMethod -uri "api/now/v2/table/sys_user?sysparm_limit=1"

#Example POST command
$Body = @{first_name="john";last_name="smith"} | ConvertTo-json
$Response = Invoke-SNOWRestMethod -uri "api/now/v2/table/sys_user" -Method "POST" -Body $Body -Headers @{"Content-Type"="Application/Json"}
```

# Function Documentation
Further documentation can be found [here](functions/)