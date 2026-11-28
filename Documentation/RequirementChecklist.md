# IT0093 Requirement Checklist

| Week / topic | Project implementation | Status |
|---|---|---|
| Week 1: UIKit and Storyboard | `Main.storyboard`, four tabs, navigation controllers, UIKit view controllers | Implemented |
| Week 1: IBOutlets and IBActions | `HomeViewController` and `AddPatientViewController` contain outlet/action examples | Implemented |
| Week 2: Navigation and data passing | Manual `showPatientPreview` segue calls `performSegue` and passes six values in `prepare` | Implemented |
| Week 2: Auto Layout | Storyboard safe areas plus programmatic constraints and stack views | Implemented |
| Week 3: UITableView | Patient, consultation, referral, and More lists | Implemented |
| Week 3: Reusable custom cell | `PatientTableViewCell` and `ConsultationTableViewCell` | Implemented |
| Week 4: Core Data CRUD | Patient create/read/edit/delete-or-archive, consultation and SOAP persistence | Implemented |
| Week 4: Relationships | Patient–consultation, consultation–SOAP, note–revision, patient–referral/attachment | Implemented |
| Week 5: UserDefaults | Physician name, branch, notifications, onboarding flag, appearance mode | Implemented |
| Week 5: URLSession/Codable | `SyncService` downloads and decodes non-sensitive reference records | Implemented; submission endpoint must be published |
| Week 6: Photo picker and FileManager | Shared `FileStorageManager`, profile photo, attachment gallery | Implemented |
| Week 6: UICollectionView | `AttachmentGalleryViewController` with flow layout | Implemented |
| Week 7: Core Location and MapKit | Two demo branches, permission handling, selected-branch distance | Implemented; verified coordinates still needed |
| Week 7: AVFoundation | Audio was optional in the project prompt and was not added to keep required features reliable | Not included |
| Week 8: XCTest | Five passing Swift Package XCTest cases | Implemented and run |
| Week 8: Integration testing | Written end-to-end plan with observed and pending results | Implemented |
| Additional local login | Login/Register gate, Keychain password storage, persistent session, and logout | Implemented; does not change roles or clinical permissions |

## Important function notes

- Core Data starts in `PersistenceController.loadAndSeed()`. Screens fetch using typed `NSFetchRequest` values and call `saveContext()` only after valid changes.
- `AddPatientViewController.saveTapped()` triggers the manual storyboard segue. `prepare(for:sender:)` copies the name, birth date, contact number, sex, branch, and active flag into the preview screen.
- `SOAPNoteViewController.approveNote()` checks all four fields, asks for confirmation, changes the note to Approved, and makes the text views read-only. `amendNote()` saves a revision record before editing is allowed again.
- `SyncService.sync()` validates downloaded records first. It replaces old reference records and saves new ones in one background-context transaction, so a download or save error keeps the previous collection.
- `FileStorageManager` generates one filename, saves or loads the image from Application Support, and deletes old files. Core Data stores the filename instead of an absolute path.
- `ClinicMapViewController.refreshDistance()` uses `CLLocation.distance(from:)`. If permission is denied, the branch markers still work and the distance text explains that location is unavailable.
