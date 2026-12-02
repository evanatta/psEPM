function Get-EPMReportExecution {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, ValueFromPipelineByPropertyName = $true)]
        [string]$SetId,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[^"]+$')]
        [string[]]$ReportType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('EVENTS', 'POLICIES', 'ENDPOINTS', 'ADMIN_AUDIT')]
        [string[]]$ReportGroupType,

        [Parameter(Mandatory = $false)]
        [ValidateSet('NEVER', 'MINUTES_5', 'MINUTES_15', 'HOURLY', 'DAILY', 'WEEKLY', 'BIWEEKLY', 'MONTHLY')]
        [string[]]$Recurrence,

        [Parameter(Mandatory = $false, ValueFromPipelineByPropertyName = $true)]
        [ValidatePattern('^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')]
        [string[]]$ReportId,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[^"]+$')]
        [string]$DisplayNameStartsWith,

        [Parameter(Mandatory = $false)]
        [datetime]$DateFrom,

        [Parameter(Mandatory = $false)]
        [datetime]$DateTo,

        [Parameter(Mandatory = $false)]
        [string]$Filter,

        [Parameter(Mandatory = $false)]
        [ValidateSet('scheduledAt', 'displayName', 'reportType', 'reportGroupType')]
        [string]$SortBy = 'scheduledAt',

        [Parameter(Mandatory = $false)]
        [ValidateSet('asc', 'desc')]
        [string]$SortDirection = 'desc',

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 1000)]
        [int]$PageSize = 1000,

        [Parameter(Mandatory = $false)]
        [int]$First = 0
    )

    process {
        $clauses = New-Object System.Collections.Generic.List[string]
        foreach ($pair in @(
                @('reportType', $ReportType),
                @('reportGroupType', $ReportGroupType),
                @('recurrence', $Recurrence),
                @('reportId', $ReportId))) {
            $values = @($pair[1] | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() })
            if ($values.Count -eq 1) {
                $clauses.Add(('{0} EQ "{1}"' -f $pair[0], $values[0]))
            } elseif ($values.Count -gt 1) {
                $clauses.Add(('{0} IN {1}' -f $pair[0], (($values | ForEach-Object { '"{0}"' -f $_ }) -join ', ')))
            }
        }
        if (-not [string]::IsNullOrWhiteSpace($DisplayNameStartsWith)) { $clauses.Add(('displayName STARTSWITH "{0}"' -f $DisplayNameStartsWith.Trim())) }
        if ($PSBoundParameters.ContainsKey('DateFrom') -or $PSBoundParameters.ContainsKey('DateTo')) {
            $from = if ($PSBoundParameters.ContainsKey('DateFrom')) { $DateFrom.ToUniversalTime() } else { [datetime]::UtcNow.AddDays(-1) }
            $to = if ($PSBoundParameters.ContainsKey('DateTo')) { $DateTo.ToUniversalTime() } else { [datetime]::UtcNow }
            if ($from -lt [datetime]::UtcNow.AddDays(-30) -or ($to - $from).TotalDays -gt 30) {
                $PSCmdlet.ThrowTerminatingError((New-Object System.Management.Automation.ErrorRecord((New-Object System.ArgumentException('The API only accepts a scheduledAt range that starts within the last 30 days and spans at most 30 days.')), 'EPMInvalidDateRange', 'InvalidArgument', $SetId)))
            }
            $format = 'yyyy-MM-ddTHH:mm:ssZ'
            $culture = [System.Globalization.CultureInfo]::InvariantCulture
            $clauses.Add(('scheduledAt BETWEEN "{0}", "{1}"' -f $from.ToString($format, $culture), $to.ToString($format, $culture)))
        }
        if (-not [string]::IsNullOrWhiteSpace($Filter)) { $clauses.Add($Filter.Trim()) }

        $request = @{
            Method       = 'POST'
            Path         = ('Sets/{0}/Reports/Executions/search' -f $SetId)
            ItemProperty = 'reportExecutions'
            Query        = @{ sortBy = $SortBy; sortDir = $SortDirection }
            PageSize     = $PageSize
            First        = $First
        }
        if ($clauses.Count -gt 0) { $request.Body = @{ filter = ($clauses -join ' AND ') } }

        $items = Invoke-EPMPagedRequest @request
        foreach ($item in $items) {
            if ($null -eq $item.PSObject.Properties['SetId']) { $item | Add-Member -MemberType NoteProperty -Name SetId -Value $SetId }
            $item.PSObject.TypeNames.Insert(0, 'psEPM.ReportExecution')
            $item
        }
    }
}
