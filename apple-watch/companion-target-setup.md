# Adding a watchOS companion target

Xcode 26, 2026-08 to 2026-09.

## The wizard

`File › New › Target › watchOS › App`. "Watch App for Existing iOS App" is the one you want, and its
app dropdown can come up **empty (`None`)** even with an iOS app target in the project.

"Watch-only App" creates **two** targets: `<Name> Watch App` (the real one, `SDKROOT = watchos`) and
`<Name>`, an iOS `watchapp2-container` app that ships the watch app standalone. If you already have an
iOS app, the container installs as a second app. Delete it in the Xcode UI.

Commit before running the wizard
([../xcode-project/pbxproj-editing.md](../xcode-project/pbxproj-editing.md)).

## What makes it a companion

The radio button just writes these, and you can set them yourself:

1. **Bundle id** = `<iOS bundle id>.watchkitapp`
2. **`WKCompanionAppBundleIdentifier`** = `<iOS bundle id>` in the watch app's Info.plist
3. **An `Embed Watch Content` copy-files phase plus a target dependency, on the iOS target**
   (`dstSubfolderSpec = 16`, `dstPath = "$(CONTENTS_FOLDER_PATH)/Watch"`)

**Remove `INFOPLIST_KEY_WKWatchOnly = YES`**: it's on the allowlist, ships, and declares the app
standalone. `WKApplication = true` is generated automatically.

`HKHealthStore.startWatchApp(toHandle:)` and `WCSession` both work only with the companion. Get the
pairing wrong and neither reports a pairing problem; it shows up later as a connectivity bug.

## Deployment target

The wizard set `WATCHOS_DEPLOYMENT_TARGET = 26.5` regardless of the paired watch. Set it to the oldest
watch you support and confirm `MinimumOSVersion` in the built plist. A low target also makes the
compiler refuse API the watch doesn't have, unless it's wrapped in `#available`. Don't raise it
casually.

## Install the watchOS platform first

Embedding blocks every scheme action until it's installed
([../xcode-project/build-commands.md](../xcode-project/build-commands.md)).

## A watch app with no icon won't install

The template's `AppIcon.appiconset/` has **only `Contents.json`**: a 1024×1024 slot with no image.
The build succeeds with zero warnings, it's signed correctly, the iPhone's Watch app lists it under
Available Apps, and Install fails with **"This app could not be installed at this time."**

Confirm (all three agree):

```bash
ls "<App>.app/Watch/<Watch App>.app/"                  # no Assets.car
plutil -p "<...>/Info.plist" | grep CFBundleIcon       # no CFBundleIconName
ls "<Watch App>/Assets.xcassets/AppIcon.appiconset/"   # only Contents.json
```

Fix: add a **1024×1024 PNG with no alpha channel** and `"filename": "<name>.png"` to its
`Contents.json` entry. watchOS applies its own circular mask, so keep the design centered. Rebuild,
confirm `Assets.car` and `CFBundleIconName` exist. If the iPhone's Watch app still refuses, force-quit
it; it caches the available-apps list.

## Background modes

A watch app launched from the phone needs `WKBackgroundModes`, not just `UIBackgroundModes`. See
[launch-from-phone.md](launch-from-phone.md).
