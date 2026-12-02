@{
    RootModule           = 'psEPM.psm1'
    ModuleVersion        = '0.1.1'
    GUID                 = '2df18df8-f357-4415-8b10-5cac2904ccf3'
    Author               = 'Eric Vanatta'
    Copyright            = '(c) 2026 Eric Vanatta'
    Description          = 'PowerShell module for the Endpoint Privilege Manager REST API.'
    PowerShellVersion    = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')
    FunctionsToExport    = @(
        'New-EPMSession',
        'Get-EPMSession',
        'Use-EPMSession',
        'Close-EPMSession',
        'Get-EPMSet',
        'ConvertTo-EPMFilter',
        'Get-EPMEndpoint',
        'Get-EPMEndpointInventory',
        'Get-EPMEndpointSummary',
        'Update-EPMEndpoint',
        'Move-EPMEndpoint',
        'Remove-EPMEndpoint',
        'Uninstall-EPMEndpoint',
        'Get-EPMEndpointGroup',
        'Get-EPMEndpointGroupValue',
        'New-EPMEndpointGroup',
        'Set-EPMEndpointGroup',
        'Remove-EPMEndpointGroup',
        'Add-EPMEndpointGroupMember',
        'Remove-EPMEndpointGroupMember',
        'Get-EPMPolicy',
        'New-EPMPolicy',
        'Set-EPMPolicy',
        'Remove-EPMPolicy',
        'Set-EPMPolicyElevation',
        'Export-EPMPolicy',
        'Get-EPMApplicationGroup',
        'New-EPMApplicationGroup',
        'Set-EPMApplicationGroup',
        'Remove-EPMApplicationGroup',
        'Get-EPMAgentConfiguration',
        'New-EPMAgentConfiguration',
        'Set-EPMAgentConfiguration',
        'Remove-EPMAgentConfiguration',
        'Get-EPMThreatProtectionPolicy',
        'Get-EPMPolicyRecommendation',
        'Get-EPMEvent',
        'Get-EPMEventAggregation',
        'Get-EPMPolicyAudit',
        'Get-EPMPolicyAuditAggregation',
        'Get-EPMSignInAudit',
        'Get-EPMSignInAuditAggregation',
        'Get-EPMAdminAudit',
        'Get-EPMVideo',
        'Get-EPMApplicationCatalog',
        'Get-EPMFileInstance',
        'New-EPMReport',
        'Get-EPMAgentPackage',
        'Get-EPMEndpointPackage',
        'Get-EPMPackageConfiguration',
        'Get-EPMReportExecution',
        'Get-EPMReportUrl',
        'Remove-EPMVideo',
        'Get-EPMPackageUrl'
    )
    FormatsToProcess     = @('psEPM.Format.ps1xml')
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @('EPM', 'EndpointPrivilegeManager', 'REST', 'API')
            LicenseUri   = 'https://opensource.org/licenses/MIT'
            ProjectUri   = 'https://github.com/evanatta/psEPM'
            ReleaseNotes = 'https://github.com/evanatta/psEPM/blob/main/CHANGELOG.md'
        }
    }
}
