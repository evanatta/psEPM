function Remove-EPMVideo {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [string]$SetId,

        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidatePattern('^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')]
        [string[]]$VideoId
    )

    process {
        $ids = @($VideoId | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() })
        if ($ids.Count -eq 0) {
            $PSCmdlet.ThrowTerminatingError((New-Object System.Management.Automation.ErrorRecord((New-Object System.ArgumentException('Remove-EPMVideo requires at least one -VideoId. An empty filter is not sent.')), 'EPMEmptyFilter', 'InvalidArgument', $SetId)))
        }
        $deleteFilter = 'videoId IN {0}' -f (($ids | ForEach-Object { '"{0}"' -f $_ }) -join ',')

        $target = 'Set {0}, videos {1}' -f $SetId, ($ids -join ', ')
        if (-not $PSCmdlet.ShouldProcess($target, 'Delete audit videos')) { return }

        $null = Invoke-EPMRestMethod -Method DELETE -Path ('Sets/{0}/Videos' -f $SetId) -Body @{ filter = $deleteFilter }
        $result = [pscustomobject]@{
            SetId   = $SetId
            VideoId = $ids
            Filter  = $deleteFilter
        }
        $result.PSObject.TypeNames.Insert(0, 'psEPM.VideoRemoval')
        $result
    }
}
