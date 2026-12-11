---
external help file: PSSnow-help.xml
Module Name: PSSnow
online version: docs/functions/Get-SNOWSCItem.md
schema: 2.0.0
---

# Get-SNOWSCItem

## SYNOPSIS
Retrieves a sc_cat_item record from SNOW

## SYNTAX

```
Get-SNOWSCItem [[-access_type] <String>] [[-active] <Boolean>] [[-availability] <String>]
 [[-billable] <Boolean>] [[-category] <String>] [[-checked_out] <String>] [[-cost] <String>]
 [[-custom_cart] <String>] [[-delivery_plan] <String>] [[-delivery_plan_script] <String>]
 [[-delivery_time] <String>] [[-description] <String>] [[-display_price_property] <String>]
 [[-entitlement_script] <String>] [[-flow_designer_flow] <String>] [[-fulfillment_automation_level] <String>]
 [[-group] <String>] [[-hide_sp] <Boolean>] [[-icon] <String>] [[-ignore_price] <Boolean>] [[-image] <String>]
 [[-list_price] <String>] [[-location] <String>] [[-mandatory_attachment] <Boolean>] [[-meta] <String>]
 [[-mobile_hide_price] <Boolean>] [[-mobile_picture] <String>] [[-mobile_picture_type] <String>]
 [[-model] <String>] [[-name] <String>] [[-no_attachment_v2] <Boolean>] [[-no_cart] <Boolean>]
 [[-no_cart_v2] <Boolean>] [[-no_delivery_time_v2] <Boolean>] [[-no_order] <Boolean>]
 [[-no_order_now] <Boolean>] [[-no_proceed_checkout] <Boolean>] [[-no_quantity] <Boolean>]
 [[-no_quantity_v2] <Boolean>] [[-no_search] <Boolean>] [[-no_wishlist_v2] <Boolean>] [[-omit_price] <Boolean>]
 [[-order] <String>] [[-ordered_item_link] <String>] [[-owner] <String>] [[-picture] <String>]
 [[-preview] <String>] [[-price] <String>] [[-published_ref] <String>] [[-recurring_frequency] <String>]
 [[-recurring_price] <String>] [[-request_method] <String>] [[-roles] <String>] [[-sc_catalogs] <String>]
 [[-sc_ic_item_staging] <String>] [[-sc_ic_version] <String>] [[-sc_template] <String>]
 [[-short_description] <String>] [[-show_variable_help_on_load] <Boolean>] [[-start_closed] <Boolean>]
 [[-state] <String>] [[-taxonomy_topic] <String>] [[-template] <String>] [[-template_manager_roles] <String>]
 [[-type] <String>] [[-use_sc_layout] <Boolean>] [[-vendor] <String>] [[-visible_bundle] <Boolean>]
 [[-visible_guide] <Boolean>] [[-visible_standalone] <Boolean>] [[-workflow] <String>]
 [-ProgressAction <ActionPreference>] [-Sys_ID <String>] [-Query <String>] [-Fields <Array>]
 [-DisplayValue <String>] [-ExcludeReferenceLinks] [-Offset <Int32>] [-Limit <Int32>] [-RestrictDomain]
 [-SysParmView <String>] [<CommonParameters>]
```

## DESCRIPTION
Gets a record from the sc_cat_item table

## EXAMPLES

### EXAMPLE 1
```powershell
Get-SNOWSCItem -limit 1 -verbose
Returns a single record from sc_cat_item
```

## PARAMETERS

### -access_type
Returns records where the 'access_type' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -active
Returns records where the 'active' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -availability
Returns records where the 'availability' field matches this value.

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

### -billable
Returns records where the 'billable' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -category
Returns records where the 'category' field matches this value.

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

### -checked_out
Returns records where the 'checked_out' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 6
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -cost
Returns records where the 'cost' field matches this value.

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

### -custom_cart
Returns records where the 'custom_cart' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: cart

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -delivery_plan
Returns records where the 'delivery_plan' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: execution_plan

Required: False
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -delivery_plan_script
Returns records where the 'delivery_plan_script' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 10
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -delivery_time
Returns records where the 'delivery_time' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 11
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -description
Returns records where the 'description' field matches this value.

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

### -display_price_property
Returns records where the 'display_price_property' field matches this value.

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

### -entitlement_script
Returns records where the 'entitlement_script' field matches this value.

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

### -flow_designer_flow
Returns records where the 'flow_designer_flow' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: flow

Required: False
Position: 15
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -fulfillment_automation_level
Returns records where the 'fulfillment_automation_level' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 16
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -group
Returns records where the 'group' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: fulfillment_group

Required: False
Position: 17
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -hide_sp
Returns records where the 'hide_sp' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide_on_service_portal

Required: False
Position: 18
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -icon
Returns records where the 'icon' field matches this value.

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

### -ignore_price
Returns records where the 'ignore_price' field matches this value.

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

### -image
Returns records where the 'image' field matches this value.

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

### -list_price
Returns records where the 'list_price' field matches this value.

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

### -location
Returns records where the 'location' field matches this value.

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

### -mandatory_attachment
Returns records where the 'mandatory_attachment' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 24
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -meta
Returns records where the 'meta' field matches this value.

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

### -mobile_hide_price
Returns records where the 'mobile_hide_price' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide_price__mobile_listings_

Required: False
Position: 26
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -mobile_picture
Returns records where the 'mobile_picture' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: classic_mobile_picture

Required: False
Position: 27
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -mobile_picture_type
Returns records where the 'mobile_picture_type' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: classic_mobile_picture_type

Required: False
Position: 28
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -model
Returns records where the 'model' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 29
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
Position: 30
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_attachment_v2
Returns records where the 'no_attachment_v2' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide_attachment

Required: False
Position: 31
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_cart
Returns records where the 'no_cart' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 32
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_cart_v2
Returns records where the 'no_cart_v2' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide__add_to_cart_

Required: False
Position: 33
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_delivery_time_v2
Returns records where the 'no_delivery_time_v2' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide_delivery_time

Required: False
Position: 34
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_order
Returns records where the 'no_order' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 35
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_order_now
Returns records where the 'no_order_now' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 36
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_proceed_checkout
Returns records where the 'no_proceed_checkout' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 37
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_quantity
Returns records where the 'no_quantity' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 38
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_quantity_v2
Returns records where the 'no_quantity_v2' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide_quantity

Required: False
Position: 39
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -no_search
Returns records where the 'no_search' field matches this value.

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

### -no_wishlist_v2
Returns records where the 'no_wishlist_v2' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: hide__add_to_wish_list_

Required: False
Position: 41
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -omit_price
Returns records where the 'omit_price' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: omit_price_in_cart

Required: False
Position: 42
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -order
Returns records where the 'order' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 43
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ordered_item_link
Returns records where the 'ordered_item_link' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 44
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -owner
Returns records where the 'owner' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 45
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -picture
Returns records where the 'picture' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 46
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -preview
Returns records where the 'preview' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: preview_link

Required: False
Position: 47
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -price
Returns records where the 'price' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 48
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -published_ref
Returns records where the 'published_ref' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: published_item

Required: False
Position: 49
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -recurring_frequency
Returns records where the 'recurring_frequency' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: recurring_price_frequency

Required: False
Position: 50
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -recurring_price
Returns records where the 'recurring_price' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 51
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -request_method
Returns records where the 'request_method' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 52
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
Position: 53
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -sc_catalogs
Returns records where the 'sc_catalogs' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: catalogs

Required: False
Position: 54
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -sc_ic_item_staging
Returns records where the 'sc_ic_item_staging' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: created_from_item_design

Required: False
Position: 55
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -sc_ic_version
Returns records where the 'sc_ic_version' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: published_version

Required: False
Position: 56
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -sc_template
Returns records where the 'sc_template' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases: associated_template

Required: False
Position: 57
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -short_description
Returns records where the 'short_description' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 58
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -show_variable_help_on_load
Returns records where the 'show_variable_help_on_load' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: expand_help_for_all_questions

Required: False
Position: 59
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -start_closed
Returns records where the 'start_closed' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases:

Required: False
Position: 60
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -state
Returns records where the 'state' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 61
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -taxonomy_topic
Returns records where the 'taxonomy_topic' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 62
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -template
Returns records where the 'template' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 63
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -template_manager_roles
Returns records where the 'template_manager_roles' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 64
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -type
Returns records where the 'type' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 65
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -use_sc_layout
Returns records where the 'use_sc_layout' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: use_cart_layout

Required: False
Position: 66
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -vendor
Returns records where the 'vendor' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 67
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -visible_bundle
Returns records where the 'visible_bundle' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: visible_on_bundles

Required: False
Position: 68
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -visible_guide
Returns records where the 'visible_guide' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: visible_on_guides

Required: False
Position: 69
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -visible_standalone
Returns records where the 'visible_standalone' field matches this value.

```yaml
Type: System.Boolean
Parameter Sets: (All)
Aliases: visible_elsewhere

Required: False
Position: 70
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -workflow
Returns records where the 'workflow' field matches this value.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: 71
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

[https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCItem](https://github.com/insomniacc/PSSnow/wiki/Get-SNOWSCItem)

[https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest](https://docs.servicenow.com/csh?topicname=c_TableAPI.html&version=latest)

