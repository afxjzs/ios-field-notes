# Installing the watch app, and when it fails silently

Series 5, watchOS 10.6.2, iPhone on iOS 26/27, 2026-09-25 to 2026-09-29.

## How installing works

You install the **iPhone** app. The watch app is offered in the iPhone's Watch app (My Watch → your
app → Install), or installed automatically if that's on. The copy is quick (317 KB in about 4 s); the
watch's own install takes **minutes**. Wear the watch, awake, while it installs. Show a build number
on the watch app's first screen and check it matches the phone before testing.

## Install turns back into "Install" with no message

Neither screen says why. The **iPhone** logs the watch's verdict from `appconduitd`:

```bash
sudo log collect --device-udid <phone hardware UDID> --last 30m --output ./phone.logarchive
command log show ./phone.logarchive \
  --predicate 'process == "appconduitd" AND eventMessage CONTAINS "<watch bundle id>"' --style compact
```

| Code | Cause | Fix |
|---|---|---|
| `0xe8008015` *A valid provisioning profile for this executable was not found* | **The watch isn't in the profile.** Xcode registers a device when it connects to it; a watch it never reaches never gets registered. For seven weeks every build's profile listed two iPhones and no watch. | Add the watch's UDID at developer.apple.com → Devices. Then **move Xcode's cached profile aside** from `~/Library/Developer/Xcode/UserData/Provisioning Profiles/`: `-allowProvisioningUpdates` keeps using a cached profile that's still valid and never compares its device list. |
| `0xe8008017` *A signed resource has been added, modified, or deleted* | An **incremental build** copied a new `embedded.mobileprovision` into the nested watch app **without re-signing it** (no `CodeSign` step for the watch target in the log). | Build **clean**. Verify the nested bundle (below). |
| `Install of <id> was not acknowledged in 60 seconds` | Watch installer went silent; seen once with the watch asleep on its charger, then stuck on "Uninstalling…" | Collect the phone log first, then restart the watch and install again while wearing it. Sleep as the cause isn't established. |

Check the profile **in the built watch app**:

```bash
security cms -D -i "<App>.app/Watch/<Watch App>.app/embedded.mobileprovision" -o /tmp/p.plist
plutil -extract ProvisionedDevices json -o - /tmp/p.plist   # must include the watch's UDID
```

## Verify the nested signature, not the outer one

`codesign --verify --deep --strict` on the **outer** iPhone app said `valid on disk` for the build the
watch rejected with `0xe8008017`. Only the nested check showed the modified profile:

```bash
codesign --verify --strict "<App>.app/Watch/<Watch App>.app"
```

A sideload script for a watch app should build clean and run this before installing
([../templates/](../templates/INDEX.md)).

## Prove which build is on the watch

A finished install logs `watchKitAppExecutableHash=<hex>` in `appconduitd`. It's the SHA-256 of the
watch executable, so `shasum -a 256` of your build proves the match.

## Developer Mode appears only after an install

The watch had no Developer Mode row in Settings → Privacy & Security until the first
development-signed app installed. Opening the app then asked for it, and the row appeared. Turn it on;
the watch restarts. Xcode never connected to the watch.

## The missing icon

"This app could not be installed at this time." is usually the template's empty app icon. See
[companion-target-setup.md](companion-target-setup.md).

## After every install, re-grant Health access on the watch

Installs reset part of the watch's HealthKit grant. See
[../healthkit/authorization.md](../healthkit/authorization.md).
