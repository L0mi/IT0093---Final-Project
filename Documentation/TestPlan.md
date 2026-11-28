# Test Plan

Date tested: November 28, 2026

Only checks that were actually run have a Pass result. The other rows are ready for the student's final hands-on test.

| Test ID | Feature | Test steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| TP-01 | Build | Build Debug for iPhone 17 simulator | No compiler errors | `xcodebuild` completed successfully | Pass |
| TP-02 | Utility tests | Run `swift test` | All tests pass | 5 tests ran with 0 failures | Pass |
| TP-03 | Add patient | Patients → + → fill fields → Review and Save | Preview receives values and patient appears | Not run manually yet | Not tested |
| TP-04 | Edit patient | Open patient → Edit → change contact/branch | Updated values remain after returning | Not run manually yet | Not tested |
| TP-05 | Save consultation | Add consultation, enable consent, enter transcript | Draft consultation is saved | Not run manually yet | Not tested |
| TP-06 | Save SOAP draft | Enter all SOAP fields → Save Draft | Draft remains editable | Not run manually yet | Not tested |
| TP-07 | Approve SOAP note | Review → Approve → confirm | Status becomes Approved and fields lock | Not run manually yet | Not tested |
| TP-08 | Persistence | Save records, terminate app, relaunch | Records return from Core Data | Seed data returned after relaunch; newly entered record not tested | Partial |
| TP-09 | UserDefaults | Save settings, terminate, relaunch | Settings restore | Not run manually yet | Not tested |
| TP-10 | Remote sync | More → Remote Resources → Sync | List is replaced with downloaded records | Not run in UI yet | Not tested |
| TP-11 | Network failure | Disable network and tap Sync | Clear error, old records remain | Not run manually yet | Not tested |
| TP-12 | Profile photo | Select photo, relaunch | Photo is restored | Not run manually yet | Not tested |
| TP-13 | Multiple photos | Add 2+ gallery images | All selected images appear for chosen patient | Not run manually yet | Not tested |
| TP-14 | Location denied | Deny location permission and open map | Markers remain; distance unavailable message appears | Not run manually yet | Not tested |
| TP-15 | Referral | Add referral, then change status | Referral persists with selected status | Not run manually yet | Not tested |
| TP-16 | Segue data | Add patient and open confirmation | Six input values appear on preview | Not run manually yet | Not tested |
| TP-17 | iPhone 17 layout | Launch app and inspect dashboard screenshot | Dashboard, cards, tabs, and scroll content render | App launched and dashboard rendered | Pass |
| TP-18 | Second iPhone size | Launch on iPhone 18 Pro Max | Layout remains usable | App launched; dashboard, scroll content, and tab bar rendered | Pass |
| TP-19 | Dark appearance | Settings → Appearance → Dark → Save → relaunch | All screens use dark system colors and the choice remains saved | Dashboard rendered correctly in simulator light and dark appearances; saving and relaunching the Settings choice still needs a manual tap-through | Partial |
| TP-20 | Local account entry | Launch with no account → inspect Register → create account → log out → log in | Registration opens the app, logout returns to Login, and the same credentials work again | Registration screen launched and rendered on iPhone 17; credential entry and logout still need a manual tap-through | Partial |
