# MediScribe

MediScribe is my IT0093 final project. It is a small iPhone app for fictional patient records, consultation transcripts, SOAP notes, referrals, photos, and clinic reference information. It is only an academic prototype and must not be used for real patient care.

## Requirements

- macOS with Xcode 27.2 or a compatible newer version
- iOS 18 or newer simulator
- Internet access only for the optional Clinic Reference sync

## Open and run

1. Open `Mediscribe.xcodeproj` in Xcode.
2. Choose the `Mediscribe` scheme.
3. Select an iPhone simulator.
4. Press Run.

The app uses UIKit, Main.storyboard, Auto Layout, MVC-style view controllers, Core Data, and UserDefaults. The first launch adds one fictional patient and one fictional draft consultation so the screens are not empty.

## Main features

- Dashboard statistics and quick actions
- Local Login/Register screen with passwords stored in iOS Keychain
- Searchable patient list, add, edit, archive, duplicate warning, and safe delete
- Local consultation transcript and consent record
- SOAP draft, review, approval, read-only approved version, and amendments
- Local referral tracking with four statuses
- Profile photo and multi-image attachment gallery using private app storage
- Two temporary demo clinic markers and optional user distance
- UserDefaults settings
- System, Light, and Dark appearance settings
- Non-sensitive remote JSON sync stored separately in Core Data

## Storage and permissions

Clinical records stay in the local Core Data SQLite store. Settings, local account names, and the signed-in session use UserDefaults, while account passwords are stored in iOS Keychain. Images are saved in the app's Application Support folder, while Core Data stores only their filenames. The app can request Photos and Location permission. The selected appearance is saved in UserDefaults and restored on relaunch. Microphone text is included for the optional audio feature, but audio recording is not part of this version.

## Remote JSON setup

The included `clinic-reference.json` is the exact sample file to publish. A local file by itself does not satisfy the course requirement.

1. Create a public GitHub repository or use the MediScribe repository.
2. Put `clinic-reference.json` in the repository root.
3. In repository Settings → Pages, deploy from the `main` branch and root folder.
4. Wait for the HTTPS Pages URL, such as `https://USERNAME.github.io/Mediscribe/clinic-reference.json`.
5. Replace the `endpoint` value in `Mediscribe/SyncService.swift` with that URL.
6. Open the URL in a browser and make sure it returns the JSON before testing Sync.

The app currently uses JSONPlaceholder so the network workflow can be tested immediately without patient data. Before submission, publish the provided JSON and replace that demo URL.

## Automated tests

Run `swift test` from the repository root. These XCTest cases cover SOAP completeness, valid consultation statuses, and unique image filenames.

## Known limitations

- Clinic coordinates are temporary demo locations because owner-verified coordinates were not supplied.
- The remote JSON file still needs to be published and its URL placed in `SyncService.swift`.
- Referrals are local records only and do not share records with another device.
- Login is a local demonstration gate only. It does not provide user roles, separate patient records per account, or server authentication.
- There is no separate clinical-record encryption layer, server database, speech-to-text, or medical AI.
- Photo and location permission flows still need a final manual check on a physical iPhone.

More submission notes are in the `Documentation` folder.
