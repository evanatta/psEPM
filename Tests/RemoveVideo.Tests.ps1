BeforeAll {
    Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'psEPM/psEPM.psd1') -Force
    $token = ConvertTo-SecureString 'fake-token' -AsPlainText -Force
    New-EPMSession -Token $token -BaseURI 'https://api.example.test'
}

Describe 'Remove-EPMVideo' {
    BeforeAll {
        Mock -ModuleName psEPM Invoke-EPMRestMethod { $null }
    }

    It 'sends DELETE with a videoId IN filter' {
        $result = Remove-EPMVideo -SetId 'set-1' -VideoId '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000002' -Confirm:$false
        $result.PSObject.TypeNames[0] | Should -Be 'psEPM.VideoRemoval'
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -Times 1 -Exactly -ParameterFilter {
            $Method -eq 'DELETE' -and $Path -ceq 'Sets/set-1/Videos' -and $Body.filter -ceq 'videoId IN "00000000-0000-0000-0000-000000000001","00000000-0000-0000-0000-000000000002"'
        }
    }

    It 'does not call the API with -WhatIf' {
        Remove-EPMVideo -SetId 'set-1' -VideoId '00000000-0000-0000-0000-000000000001' -WhatIf
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -Times 0 -Exactly
    }

    It 'rejects an ID that is not a GUID' {
        { Remove-EPMVideo -SetId 'set-1' -VideoId 'x" OR 1' -Confirm:$false } | Should -Throw
    }

    It 'accepts videos from Get-EPMVideo on the pipeline' {
        [pscustomobject]@{ SetId = 'set-1'; videoId = '00000000-0000-0000-0000-000000000001' } | Remove-EPMVideo -Confirm:$false | Out-Null
        Should -Invoke -ModuleName psEPM Invoke-EPMRestMethod -Times 1 -Exactly -ParameterFilter { $Body.filter -ceq 'videoId IN "00000000-0000-0000-0000-000000000001"' }
    }
}
