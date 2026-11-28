# End-to-End Integration Test Plan

## Flow A — Patient to approved SOAP note

| Test ID | Feature | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| IT-01 | Full clinical flow | Add fictional patient → save consultation with consent → complete SOAP → approve → relaunch | Patient, consultation, approved note, and relationships remain | Not run end-to-end yet | Not tested |
| IT-02 | Amendment flow | Open approved note → Create Amendment → enter reason → edit → save | Old version stays in revision history and new version is traceable | Not run end-to-end yet | Not tested |
| IT-03 | Duplicate safety | Add same name and date of birth twice | Warning appears; records are not merged | Not run end-to-end yet | Not tested |

## Flow B — Media, referral, and location

| Test ID | Feature | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| IT-04 | Patient media | Choose profile photo and multiple attachments → relaunch → delete one attachment | Correct patient keeps remaining images; deleted file disappears | Not run end-to-end yet | Not tested |
| IT-05 | Referral | Create a Pending referral → change to Accepted → relaunch | Updated referral remains local | Not run end-to-end yet | Not tested |
| IT-06 | Map permission | Open map, allow then deny location in Settings | Distance appears when allowed; map still works when denied | Not run end-to-end yet | Not tested |

## Flow C — Remote reference records

| Test ID | Feature | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| IT-07 | Successful sync | Publish JSON → set URL → tap Sync | Valid list replaces earlier reference records | Not run with final published endpoint | Not tested |
| IT-08 | Failed sync | Sync successfully → disconnect network → sync again | Error appears and previous records remain | Not run end-to-end yet | Not tested |

## Final device check

Repeat the main flow on a small and large iPhone simulator. Then test Photos and Location permissions on a physical iPhone if available. Do not mark these cases Pass until the steps are actually completed.

## Flow D — Local account gate

| Test ID | Feature | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| IT-09 | Register and log in | Register a local account → use the app → log out → log in with the same credentials | Keychain credential works and the same local app data remains available | Registration screen rendered; full tap-through not run yet | Partial |
| IT-10 | Invalid login | Enter an incorrect password | An understandable error appears and the app remains on Login | Not run manually yet | Not tested |
