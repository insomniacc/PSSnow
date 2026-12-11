---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWUser.md
schema: 2.0.0
---

# Get-SNOWUser

## SYNOPSIS
Retrieves a sys_user record from SNOW

## SYNTAX

```
Get-SNOWUser [[-active] <Boolean>] [[-building] <String>] [[-city] <String>] [[-company] <String>]
 [[-cost_center] <String>] [[-country] <String>] [[-department] <String>] [[-email] <String>]
 [[-employee_number] <String>] [[-enable_multifactor_authn] <Boolean>] [[-failed_attempts] <String>]
 [[-first_name] <String>] [[-gender] <String>] [[-home_phone] <String>]
 [[-internal_integration_user] <Boolean>] [[-introduction] <String>] [[-last_name] <String>]
 [[-ldap_server] <String>] [[-location] <String>] [[-locked_out] <Boolean>] [[-manager] <String>]
 [[-middle_name] <String>] [[-mobile_phone] <String>] [[-name] <String>] [[-notification] <String>]
 [[-password_needs_reset] <Boolean>] [[-phone] <String>] [[-photo] <String>] [[-preferred_language] <String>]
 [[-roles] <String>] [[-schedule] <String>] [[-source] <String>] [[-state] <String>] [[-street] <String>]
 [[-time_format] <String>] [[-time_zone] <String>] [[-title] <String>] [[-user_name] <String>]
 [[-vip] <Boolean>] [[-web_service_access_only] <Boolean>] [[-zip] <String>]
 [-ProgressAction <ActionPreference>] [-Sys_ID <String>] [-Query <String>] [-Fields <Array>]
 [-DisplayValue <String>] [-ExcludeReferenceLinks] [-Offset <Int32>] [-Limit <Int32>] [-RestrictDomain]
 [-SysParmView <String>] [<CommonParameters>]
```

## DESCRIPTION
Gets a record from the sys_user table

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWUser -limit 1 -verbose
Returns a single record from sys_user
```

## PARAMETERS

### -active
Returns records where the 'active' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -building
Returns records where the 'building' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -city
Returns records where the 'city' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -company
Returns records where the 'company' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cost_center
Returns records where the 'cost_center' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -country
Returns records where the 'country' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: country_code

Required: False
Position: 6
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -department
Returns records where the 'department' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 7
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -email
Returns records where the 'email' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -employee_number
Returns records where the 'employee_number' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -enable_multifactor_authn
Returns records where the 'enable_multifactor_authn' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: enable_multifactor_authentication

Required: False
Position: 10
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -failed_attempts
Returns records where the 'failed_attempts' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: failed_login_attempts

Required: False
Position: 11
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -first_name
Returns records where the 'first_name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 12
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -gender
Returns records where the 'gender' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 13
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -home_phone
Returns records where the 'home_phone' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 14
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -internal_integration_user
Returns records where the 'internal_integration_user' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 15
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -introduction
Returns records where the 'introduction' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: prefix

Required: False
Position: 16
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -last_name
Returns records where the 'last_name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 17
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ldap_server
Returns records where the 'ldap_server' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 18
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -location
Returns records where the 'location' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 19
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -locked_out
Returns records where the 'locked_out' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 20
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -manager
Returns records where the 'manager' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 21
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -middle_name
Returns records where the 'middle_name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 22
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -mobile_phone
Returns records where the 'mobile_phone' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 23
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -name
Returns records where the 'name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 24
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -notification
Returns records where the 'notification' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 25
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -password_needs_reset
Returns records where the 'password_needs_reset' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 26
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -phone
Returns records where the 'phone' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: business_phone

Required: False
Position: 27
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -photo
Returns records where the 'photo' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 28
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -preferred_language
Returns records where the 'preferred_language' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: language

Required: False
Position: 29
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -roles
Returns records where the 'roles' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 30
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -schedule
Returns records where the 'schedule' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 31
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -source
Returns records where the 'source' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 32
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -state
Returns records where the 'state' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: state___province

Required: False
Position: 33
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -street
Returns records where the 'street' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 34
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -time_format
Returns records where the 'time_format' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 35
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -time_zone
Returns records where the 'time_zone' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 36
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -title
Returns records where the 'title' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 37
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -user_name
Returns records where the 'user_name' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: user_id

Required: False
Position: 38
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -vip
Returns records where the 'vip' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 39
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -web_service_access_only
Returns records where the 'web_service_access_only' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 40
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -zip
Returns records where the 'zip' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: zip___postal_code

Required: False
Position: 41
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -DisplayValue
The query returns either the display value, the actual value in the database, or both.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ExcludeReferenceLinks
Removes http links from reference fields

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Fields
Which fields should be returned

```yaml
Type: System.Array
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Limit
Maximum number of records to return

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Offset
Number of records to skip, disables automatic pagination

```yaml
Type: System.Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProgressAction
Determines how PowerShell responds to progress updates (common parameter).

```yaml
Type: System.Management.Automation.ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Query
Can be copied directly from the snow web gui

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -RestrictDomain
Includes records from domains the logged in user is not configured to access (sysparm_query_no_domain). Only available to system administrators or the query_no_domain_table_api role.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -Sys_ID
The sys_id of a record to return directly

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: SysID

Required: False
Position: Named
Default value: None
Accept pipeline input: True (ByPropertyName)
Accept wildcard characters: False
```

### -SysParmView
UI view for which to render the data. Determines the fields returned in the response.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

PSCustomObject. The full table record/s.
## NOTES
Uses Get-SNOWObject as a template function.

## RELATED LINKS

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUser](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWUser)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

