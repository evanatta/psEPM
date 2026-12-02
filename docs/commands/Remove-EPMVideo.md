# Remove-EPMVideo

Deletes audit videos from a set.

API: `DELETE /Sets/{SetId}/Videos` with `{"filter":"videoId IN \"<id>\",\"<id>\""}`. Reference: [Delete videos](https://docs.cyberark.com/epm/latest/en/content/webservices/deletevideos.htm)

| Parameter | Description |
| --- | --- |
| SetId | Set ID, pipeline by property name |
| VideoId | One or more video GUIDs, pipeline by property name (`videoId` from `Get-EPMVideo`) |

Output: `SetId`, `VideoId` and `Filter`. The API returns 204 with no body.

```powershell
Get-EPMVideo -SetId $setId -Filter 'startTime LE 2026-01-01T00:00:00Z' | Remove-EPMVideo -WhatIf
```

Notes:

- `ConfirmImpact` High. IDs must be GUIDs, so no filter text can be injected, and an empty filter is never sent.
- Needs the Events, audit, and applications > Audit video > Delete permission.
- Live-tested 2026-11-30 in a dedicated test set with a non-existent ID only: HTTP 404 with an empty body. No set used for testing held a video, so a real delete has not been run.
