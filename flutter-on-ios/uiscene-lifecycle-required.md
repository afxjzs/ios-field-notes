# iOS 27: the app must adopt the UIScene lifecycle

Flutter 3.50, Xcode 27.2, iOS 27.3, 2026-11-16.

## Symptom

A Release build installed fine, opened for about half a second, and closed. `devicectl` reported exit
code 0 and printed nothing.

## Cause

The crash report ([../device-testing/crash-reports.md](../device-testing/crash-reports.md)) had
`UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption` as the top frame, with
`EXC_BREAKPOINT`. UIKit traps an app built with the iOS 27 SDK that hasn't adopted the UIScene
lifecycle. Flutter's build had warned that UIScene support "will soon be required." On that iOS it
already was.

A warning that says "soon" describes Apple's schedule, and the iOS on a test phone can already be past
it.

## Fix

Follow Flutter's own current app template (`<flutter>/packages/flutter_tools/templates/app/ios.tmpl/Runner/`):

1. **`ios/Runner/Info.plist`:** add `UIApplicationSceneManifest` with one
   `UIWindowSceneSessionRoleApplication` configuration whose `UISceneDelegateClassName` is
   `FlutterSceneDelegate` (Flutter's class, so no new Swift file and no project-file edit) and
   `UISceneStoryboardFile` is `Main`.
2. **`ios/Runner/AppDelegate.swift`:** conform to `FlutterImplicitEngineDelegate` and move **all**
   plugin registration (the generated registrant and your own channels) from
   `didFinishLaunchingWithOptions` into `didInitializeImplicitFlutterEngine(_:)`, registering against
   `engineBridge.pluginRegistry`. Under the scene lifecycle the engine doesn't exist yet in
   `didFinishLaunchingWithOptions`.

Native apps: the same trap applies. Adopt scenes before building with the iOS 27 SDK.
