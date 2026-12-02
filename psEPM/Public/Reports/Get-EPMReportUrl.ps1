function Get-EPMReportUrl {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [string]$SetId,

        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidatePattern('^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')]
        [string]$ExecutionId,

        [Parameter(Mandatory = $false)]
        [string]$OutFile
    )

    process {
        $response = Invoke-EPMRestMethod -Method GET -Path ('Sets/{0}/Reports/Executions/{1}/url' -f $SetId, $ExecutionId)
        $url = ([string]$response).Trim().Trim('"')
        if ($url -notmatch '^https://') {
            $PSCmdlet.ThrowTerminatingError((New-Object System.Management.Automation.ErrorRecord((New-Object System.InvalidOperationException('The API did not return an https download URL.')), 'EPMInvalidReportUrl', 'InvalidResult', $ExecutionId)))
        }

        $path = $null
        if ($OutFile) {
            $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile)
            Invoke-WebRequest -Uri $url -OutFile $path -UseBasicParsing -ErrorAction Stop
        }

        $item = [pscustomobject]@{
            SetId       = $SetId
            ExecutionId = $ExecutionId
            Url         = $url
            Path        = $path
        }
        $item.PSObject.TypeNames.Insert(0, 'psEPM.ReportUrl')
        $item
    }
}
