BeforeAll {
    Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'psEPM/psEPM.psd1') -Force
    $token = ConvertTo-SecureString 'fake-token' -AsPlainText -Force
    New-EPMSession -Token $token -BaseURI 'https://api.example.test'
}

Describe 'Get-EPMReportExecution' {
    BeforeAll {
        Mock -ModuleName psEPM Invoke-EPMRestMethod {
            [pscustomobject]@{
                limit            = 1000
                offset           = 0
                total            = 1
                reportExecutions = @([pscustomobject]@{ displayName = 'Weekly Security Report'; executionId = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'; reportGroupType = 'ADMIN_AUDIT'; reportType = 'EPM_ADMINISTRATOR_ACTIVITY_LIST' })
            }
        }
    }

    It 'sends no body and sorts by scheduledAt descending by default' {
        $result = @(Get-EPMReportExecution -SetId 'set-1')
        $result.Count | Should -Be 1
        $result[0].SetId | Should -Be 'set-1'
        $result[0].PSObject.TypeNames[0] | Should -Be 'psEPM.ReportExecution'
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'POST' -and $Path -ceq 'Sets/set-1/Reports/Executions/search?limit=1000&offset=0&sortBy=scheduledAt&sortDir=desc' -and -not $PSBoundParameters.ContainsKey('Body')
        }
    }

    It 'sends the filter built from parameters as plain text' {
        Get-EPMReportExecution -SetId 'set-1' -ReportGroupType ADMIN_AUDIT, ENDPOINTS -DisplayNameStartsWith 'Daily' | Out-Null
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -ParameterFilter {
            $Body.filter -ceq 'reportGroupType IN "ADMIN_AUDIT", "ENDPOINTS" AND displayName STARTSWITH "Daily"'
        }
    }

    It 'uses BETWEEN in UTC for scheduledAt' {
        $from = [datetime]::UtcNow.Date.AddDays(-7)
        $to = $from.AddDays(2)
        $expected = 'scheduledAt BETWEEN "{0}", "{1}"' -f $from.ToString('yyyy-MM-ddTHH:mm:ssZ'), $to.ToString('yyyy-MM-ddTHH:mm:ssZ')
        Get-EPMReportExecution -SetId 'set-1' -DateFrom $from -DateTo $to | Out-Null
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -ParameterFilter { $Body.filter -ceq $expected }
    }

    It 'refuses a range the API rejects (older than 30 days or longer than 30 days)' {
        { Get-EPMReportExecution -SetId 'set-1' -DateFrom ([datetime]::UtcNow.AddDays(-45)) } | Should -Throw '*30 days*'
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -Times 0 -Exactly -ParameterFilter { $Path -like '*Executions/search*' -and $Body.filter -like 'scheduledAt*' }
    }
}

Describe 'Get-EPMReportUrl' {
    It 'returns the plain text URL' {
        Mock -ModuleName psEPM Invoke-EPMRestMethod { 'https://files.example.test/reports/a1b2c3d4-e5f6-7890-abcd-ef1234567890/report.csv' }
        $result = Get-EPMReportUrl -SetId 'set-1' -ExecutionId 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
        $result.Url | Should -Be 'https://files.example.test/reports/a1b2c3d4-e5f6-7890-abcd-ef1234567890/report.csv'
        $result.PSObject.TypeNames[0] | Should -Be 'psEPM.ReportUrl'
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -ParameterFilter {
            $Method -eq 'GET' -and $Path -ceq 'Sets/set-1/Reports/Executions/a1b2c3d4-e5f6-7890-abcd-ef1234567890/url'
        }
    }

    It 'accepts executions from Get-EPMReportExecution on the pipeline' {
        Mock -ModuleName psEPM Invoke-EPMRestMethod { 'https://files.example.test/r.csv' }
        $result = [pscustomobject]@{ SetId = 'set-2'; executionId = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890' } | Get-EPMReportUrl
        $result.SetId | Should -Be 'set-2'
    }

    It 'throws when the response is not an https URL' {
        Mock -ModuleName psEPM Invoke-EPMRestMethod { '<html></html>' }
        { Get-EPMReportUrl -SetId 'set-1' -ExecutionId 'a1b2c3d4-e5f6-7890-abcd-ef1234567890' } | Should -Throw '*https download URL*'
    }
}
