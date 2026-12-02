# Get-EPMReportUrl

Gets the download URL of a generated report, and can save the file.

API: `GET /Sets/{SetId}/Reports/Executions/{ExecutionId}/url`. Reference: [Get download URL](https://docs.cyberark.com/epm/latest/en/content/webservices/reports-apis/get-presigned-url.htm)

| Parameter | Description |
| --- | --- |
| SetId | Set ID, pipeline by property name |
| ExecutionId | Execution ID from `Get-EPMReportExecution`, pipeline by property name |
| OutFile | Save the report to this path |

Output: `SetId`, `ExecutionId`, `Url` and `Path`.

```powershell
Get-EPMReportExecution -SetId $setId -First 1 | Get-EPMReportUrl -OutFile .\latest-report.csv
```

Notes:

- The API returns the URL as `text/plain`. It expires after 10 minutes. The file is downloaded without the EPM bearer token.
- Live-tested only for errors: an unknown execution ID returns HTTP 400 `EPM070021E` "Execution ID is invalid", and a non-UUID returns HTTP 400 `EPM070022E`. No execution existed, so the success path was only checked with mocks.
