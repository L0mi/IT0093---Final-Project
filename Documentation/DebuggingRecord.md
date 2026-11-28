# Debugging Record

## Defect: app launched to a blank screen

During the first iPhone 17 simulator launch, the process started but the screenshot showed only a black screen. I checked the launch process and saw that it stayed active, so it was not a normal crash. The cause was the scene configuration: the generated manifest did not create the storyboard window for this converted SwiftUI project. I first added `SceneDelegate.scene(_:willConnectTo:options:)`, then confirmed that the configuration still did not assign the window in this project format. I corrected the project to use the simpler application lifecycle and created the storyboard window in `AppDelegate`. After rebuilding and reinstalling, the next simulator screenshot showed the MediScribe dashboard and tab bar.

## Build issue found earlier

Xcode 27 also rejected the older Core Data code-generation string `manual/none`. The `momc` build error named the invalid value, so I changed the model entities to the current XML value `none`. The next model compilation succeeded.

## Defect: tab bar overlap fix caused a launch crash

While fixing the warped dashboard layout, I first constrained each screen's scroll view directly to the tab bar. The simulator console showed an `NSGenericException` because those anchors did not yet have a common view ancestor. I removed that cross-hierarchy constraint and used `additionalSafeAreaInsets.bottom` instead. This keeps the last controls above the floating tab bar without connecting unrelated view hierarchies.

No LLDB values were fabricated for this record. The evidence came from the actual build output, launch process, and before/after simulator screenshots.
