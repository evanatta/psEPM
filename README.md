# psEPM

PowerShell module for the Endpoint Privilege Manager (EPM) REST API.

> **Note:** This project is provided as-is. It is not supported by Palo Alto Networks nor an official Idira solution.

API documentation: https://docs.cyberark.com/epm/latest/en/content/landingpages/lpdeveloper.htm

The module covers the documented EPM REST API: sessions, sets, endpoints, endpoint groups, policies, application groups, agent configurations, temporary elevation, events and audits, the application catalog, the download center, and reports. [ROADMAP.md](ROADMAP.md) lists every command and the routes that are Unavailable on the regional API host. [DESIGN.md](DESIGN.md) explains how the module is built, and [CHANGELOG.md](CHANGELOG.md) lists what each version contains.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- An Identity service user (OAuth2 confidential client) with an EPM role, the Identity tenant ID, and the web app ID

## Install

```powershell
git clone https://github.com/evanatta/psEPM.git
Import-Module ./psEPM/psEPM/psEPM.psd1
```

To build a package folder, for example to copy into a folder on `$env:PSModulePath`:

```powershell
./build/Build.ps1
Import-Module ./output/psEPM/0.1.1/psEPM.psd1
```

`build/Build.ps1` copies the manifest, module file, format file, `Public`, `Private`, and `LICENSE` to `output/psEPM/<version>`, replacing any earlier output, and runs `Test-ModuleManifest` on the result. `-OutputPath` changes the output folder. `-Publish` also runs `Publish-Module`, and only works when the `PSGALLERY_API_KEY` environment variable holds a NuGet API key. The module is not published to the PowerShell Gallery.

## Use

```powershell
$cred = Get-Credential
New-EPMSession -TenantId 'abc1234' -WebAppId 'mywebapp' -Credential $cred -BaseURI 'https://api-na.epm.cyberark.cloud'

Get-EPMSet
Get-EPMSet -Name 'Lab*' | Get-EPMEndpoint -Platform Windows
Get-EPMSet -Name 'Lab*' | Get-EPMEndpoint -First 1 | Get-EPMEndpoint -InventoryType OsInfo, Hardware
Get-EPMSet -Name 'Lab*' | Get-EPMEndpointInventory -InventoryType OsInfo
$filter = ConvertTo-EPMFilter -Property name -Operator CONTAINS -Value 'APITEST'
Get-EPMEndpoint -SetId $setId -Filter $filter
Get-EPMSet -Name 'Lab*' | Get-EPMEndpointSummary
Get-EPMSet -Name 'Lab*' | Get-EPMEndpointGroup -Type Dynamic
Get-EPMSet -Name 'Lab*' | Get-EPMPolicy -Name 'Elevate'
Get-EPMSet -Name 'Lab*' | Get-EPMAgentPackage -Platform Windows -Latest | Get-EPMPackageUrl

$group = New-EPMEndpointGroup -SetId $setId -Name 'Lab group' -Type Static -Description 'Lab machines'
$group | Set-EPMEndpointGroup -Description 'Lab machines, floor 2'
Get-EPMEndpoint -SetId $setId -Name 'PC0' | Add-EPMEndpointGroupMember -GroupId $group.GroupId
Get-EPMEndpoint -SetId $setId -Name 'PC0' | Remove-EPMEndpointGroupMember -GroupId $group.GroupId -WhatIf
$group | Remove-EPMEndpointGroup -WhatIf
$group | Remove-EPMEndpointGroup

$policy = New-EPMPolicy -SetId $setId -Name 'Allow notepad' -FileName 'notepad.exe' -Description 'Inactive test'
$policy | Set-EPMPolicy -Description 'Inactive test, reviewed'
$policy | Remove-EPMPolicy -WhatIf
$policy | Remove-EPMPolicy

Set-EPMPolicyElevation -SetId $setId -AggregatedBy $aggregatedBy -Elevation Approve -WhatIf

New-EPMAgentConfiguration -SetId $setId -Name 'APITEST_AgentConfig' -EndpointId $endpointId -WhatIf
Set-EPMAgentConfiguration -SetId $setId -AgentConfigurationId $endpointId -Description 'Lab computers' -WhatIf
Remove-EPMAgentConfiguration -SetId $setId -AgentConfigurationId $endpointId -WhatIf

Export-EPMPolicy -SetId $setId -GroupType All -OutFile .\policies.epmp
$appGroup = New-EPMApplicationGroup -SetId $setId -Name 'Editors' -FileName 'notepad.exe' -Description 'Text editors'
$appGroup | Set-EPMApplicationGroup -Description 'Approved text editors'
$appGroup | Remove-EPMApplicationGroup

Get-EPMSet -Name 'Lab*' | Get-EPMAgentConfiguration
Get-EPMAgentConfiguration -SetId $setId -Default
Get-EPMSet -Name 'Lab*' | Get-EPMThreatProtectionPolicy | Where-Object IsActive
Get-EPMSet -Name 'Lab*' | Get-EPMPolicyRecommendation

Get-EPMEvent -SetId $setId -DateFrom (Get-Date).AddDays(-7) -EventType ElevationRequest -First 50
Get-EPMEventAggregation -SetId $setId -DateFrom (Get-Date).AddDays(-30) | Sort-Object totalEvents -Descending
Get-EPMPolicyAudit -SetId $setId -DateFrom (Get-Date).AddDays(-7) -EventType Block -First 50
Get-EPMPolicyAuditAggregation -SetId $setId -DateFrom (Get-Date).AddDays(-30)
Get-EPMSignInAudit -SetId $setId -DateFrom (Get-Date).AddDays(-7) -First 50
Get-EPMSignInAuditAggregation -SetId $setId -LoginResult $false
Get-EPMAdminAudit -SetId $setId -DateFrom '2026-10-01T00:00:00Z' -First 100
Get-EPMVideo -SetId $setId

Get-EPMApplicationCatalog -SetId $setId -OperatingSystem Windows -First 100
Get-EPMFileInstance -SetId $setId -DateFrom (Get-Date).AddDays(-30) -First 100

New-EPMReport -SetId $setId -ReportId $reportId -Format CSV -OutFile .\report.csv -WhatIf

Get-EPMEndpoint -SetId $setId -Filter 'name EQ "APITEST-PC"' | Update-EPMEndpoint -Platform Windows -Architecture x64 -Version $version -WhatIf
Move-EPMEndpoint -SetId $setId -EndpointId $endpointId -TargetSetId $targetSetId -WhatIf
Remove-EPMEndpoint -SetId $setId -EndpointId $endpointId -WhatIf
Uninstall-EPMEndpoint -SetId $setId -EndpointId $endpointId -WhatIf

Get-EPMSession
Close-EPMSession
```

Use the regional EPM API URL for your tenant as `-BaseURI` (for example `https://api-na.epm.cyberark.cloud`).

To test with a token you already have:

```powershell
$token = Read-Host 'Token' -AsSecureString
New-EPMSession -Token $token -BaseURI 'https://api-na.epm.cyberark.cloud'
```

## Commands

| Command | What it does |
| --- | --- |
| New-EPMSession | Gets a token and starts a session |
| Get-EPMSession | Shows the current session |
| Use-EPMSession | Switches to a saved session |
| Close-EPMSession | Clears the session |
| Get-EPMSet | Lists sets |
| ConvertTo-EPMFilter | Builds a filter string with safe quoting |
| Get-EPMEndpoint | Searches endpoints or gets one endpoint's details |
| Get-EPMEndpointInventory | Gets one inventory section for many endpoints |
| Get-EPMEndpointSummary | Counts endpoints by agent version and platform |
| Update-EPMEndpoint | Upgrades agents to a published version |
| Move-EPMEndpoint | Moves endpoints to another set |
| Remove-EPMEndpoint | Deletes endpoint records |
| Uninstall-EPMEndpoint | Sends an uninstall command to agents |
| Get-EPMEndpointGroup | Searches endpoint groups |
| Get-EPMEndpointGroupValue | Lists endpoint attribute values for dynamic group filters |
| New-EPMEndpointGroup | Creates a static or dynamic endpoint group |
| Set-EPMEndpointGroup | Updates an endpoint group's name, description, or filter |
| Remove-EPMEndpointGroup | Deletes endpoint groups by ID or filter |
| Add-EPMEndpointGroupMember | Adds endpoints to a static group by ID or filter |
| Remove-EPMEndpointGroupMember | Removes endpoints from a static group by ID or filter |
| Get-EPMPolicy | Searches policies or gets one policy's details; `-All` includes trusted sources and application groups |
| New-EPMPolicy | Creates a policy, inactive by default |
| Set-EPMPolicy | Updates a policy by merging fields or replacing the definition |
| Remove-EPMPolicy | Deletes policies |
| Export-EPMPolicy | Exports a set's policies as an .epmp file |
| Set-EPMPolicyElevation | Approves or rejects a temporary elevation request |
| Get-EPMApplicationGroup | Searches application groups or gets one group's details |
| New-EPMApplicationGroup | Creates an application group |
| Set-EPMApplicationGroup | Updates an application group |
| Remove-EPMApplicationGroup | Deletes application groups |
| Get-EPMAgentConfiguration | Searches agent configurations, gets details, or gets the product default |
| New-EPMAgentConfiguration | Creates a computer-specific agent configuration |
| Set-EPMAgentConfiguration | Updates an agent configuration by merging fields or replacing the definition |
| Remove-EPMAgentConfiguration | Deletes computer-specific agent configurations |
| Get-EPMThreatProtectionPolicy | Lists threat protection policies |
| Get-EPMPolicyRecommendation | Lists policy recommendations |
| Get-EPMEvent | Searches raw events by date, event type, or filter |
| Get-EPMEventAggregation | Searches aggregated events, one row per application and event type |
| Get-EPMPolicyAudit | Searches policy audit events by date, event type, or filter |
| Get-EPMPolicyAuditAggregation | Searches aggregated policy audits, one row per application and event type |
| Get-EPMSignInAudit | Searches endpoint sign-in audit events by date or filter |
| Get-EPMSignInAuditAggregation | Searches aggregated sign-in audit events, with a login result filter |
| Get-EPMAdminAudit | Gets the set admin audit for a date window |
| Get-EPMVideo | Searches recorded session videos |
| Remove-EPMVideo | Deletes recorded session videos by ID |
| Get-EPMApplicationCatalog | Searches the application catalog (aggregated files) |
| Get-EPMFileInstance | Searches raw file details (file instances on endpoints) |
| New-EPMReport | Generates an existing report definition (undocumented route) |
| Get-EPMReportExecution | Searches generated reports by type, group, recurrence, or date |
| Get-EPMReportUrl | Gets the download URL of a generated report and can save the file |
| Get-EPMAgentPackage | Lists agent packages available to a set |
| Get-EPMEndpointPackage | Lists agent packages available for endpoints in a set |
| Get-EPMPackageConfiguration | Gets the installation configuration and key for a package |
| Get-EPMPackageUrl | Gets a signed download URL for a package |

Command help is in [docs/commands](docs/commands).

## Tests

```powershell
Install-Module Pester -MinimumVersion 5.5.0 -Scope CurrentUser
Invoke-Pester ./Tests
```

The tests use mocks and never call a tenant.

## CI

The GitHub Actions workflow is in `.github/workflows/ci.yml`. It runs PSScriptAnalyzer and Pester on Windows PowerShell 5.1 and PowerShell 7, then builds the package folder. It does not publish.

## Credit

The layout and conventions of this module are inspired by [psPAS](https://github.com/pspete/psPAS) by Pete Maan, which is MIT licensed.

## Contributing

Use the issue templates for bugs and enhancements. Pull requests should include tests and a `CHANGELOG.md` entry under `Unreleased`.

## Support

This project is neither affiliated with nor endorsed, developed, or supported by Palo Alto Networks, Idira, or CyberArk. It is not an official Idira or CyberArk solution. Any official support channels offered by the vendor are not appropriate for seeking help with the implementation or function of this project.

Idira, CyberArk, Endpoint Privilege Manager (EPM), and Palo Alto Networks are trademarks of their respective owners.

This project is provided as-is, with no warranty. Use it at your own risk, and test in a non-production environment first.

Help should be sought by opening an issue in this repository.

## License

MIT. See [LICENSE](LICENSE).
