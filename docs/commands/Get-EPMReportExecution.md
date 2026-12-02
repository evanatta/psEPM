# Get-EPMReportExecution

Searches the generated (scheduled) reports in a set's report download center.

API: `POST /Sets/{SetId}/Reports/Executions/search?offset=<n>&limit=<n>&sortBy=<field>&sortDir=<asc|desc>` with a JSON body. Reference: [Search generated reports](https://docs.cyberark.com/epm/latest/en/content/webservices/reports-apis/search-generated-reports.htm)

| Parameter | Description |
| --- | --- |
| SetId | Set ID, pipeline by property name |
| ReportType | One or more report types, for example `EPM_ADMINISTRATOR_ACTIVITY_LIST`, `ENDPOINTS_WITH_DUPLICATES` (`EQ` or `IN`) |
| ReportGroupType | `EVENTS`, `POLICIES`, `ENDPOINTS`, `ADMIN_AUDIT` (`EQ` or `IN`) |
| Recurrence | `NEVER`, `MINUTES_5`, `MINUTES_15`, `HOURLY`, `DAILY`, `WEEKLY`, `BIWEEKLY`, `MONTHLY` |
| ReportId | One or more report definition IDs |
| DisplayNameStartsWith | `displayName STARTSWITH` |
| DateFrom, DateTo | `scheduledAt BETWEEN`, sent in UTC. One alone fills the other with the last day or now. The range must start within the last 30 days and span at most 30 days |
| Filter | Raw filter, joined with `AND` |
| SortBy | `scheduledAt` (default), `displayName`, `reportType`, `reportGroupType` |
| SortDirection | `desc` (default) or `asc` |
| PageSize | 1 to 1000, default 1000 |
| First | Stop after this many results |

Output: `psEPM.ReportExecution` rows with `displayName`, `executionId`, `recurrence`, `reportGroupType`, `reportId`, `reportSize`, `reportType`, `scheduledAt`, and `SetId`.

```powershell
Get-EPMReportExecution -SetId $setId
Get-EPMReportExecution -SetId $setId -ReportGroupType ADMIN_AUDIT -DateFrom (Get-Date).AddDays(-7) | Get-EPMReportUrl -OutFile .\admin-audit.csv
```

Notes:

- Live-tested 2026-11-30 in a test set: the `filter` is plain EPM query text. The reference says it is Base64-encoded, but a Base64 filter returns HTTP 400 `EPM070007E` "Invalid filter format".
- With no criteria the command sends no body. `{"filter": ""}`, `{}` and `{"filter": null}` all return HTTP 400 `BAD_REQUEST`; no body returns the last 24 hours.
- `scheduledAt` needs UTC with `Z`. A range starting more than 30 days ago, or longer than 30 days, returns HTTP 400 `EPM070006E`; the command refuses those before calling. A future end time is accepted.
- No set held a generated report during testing, so no rows have been seen.
