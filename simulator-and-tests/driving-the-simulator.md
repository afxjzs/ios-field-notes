# Driving the simulator from a script

Xcode 26 and 27, iPhone 17 Pro simulator, 2026-06 to 2026-11.

## Install, launch, screenshot, logs

```bash
xcrun simctl boot <UDID> && xcrun simctl bootstatus <UDID>
open "$(xcode-select -p)/Applications/Simulator.app"        # only if you want the window
xcrun simctl install <UDID> <DerivedData>/Build/Products/Debug-iphonesimulator/<App>.app
xcrun simctl launch <UDID> <bundle.id>
xcrun simctl io <UDID> screenshot out.png
xcrun simctl spawn <UDID> log show --last 5m \
  --predicate 'subsystem == "<bundle.id>"' --info --debug --style compact
```

Install can take over 120 s right after a first boot. The first launch after a boot can show the
launch image for 10+ seconds; wait before a screenshot.

Clean status bar for screenshots (re-apply after each boot):

```bash
xcrun simctl status_bar <UDID> override --time "9:41"
xcrun simctl status_bar <UDID> clear
```

## `idb` for taps and typing

`idb ui tap X Y`, `idb ui text "..."`, `idb ui swipe …`, `idb ui describe-all` (the accessibility
tree, with frames and values).

- Coordinates are **points**, not screenshot pixels (402×874 pt on an iPhone 17 Pro). Take targets
  from `describe-all` frames.
- After typing a long string, wait about 2 s and screenshot to check the field before tapping
  submit. Tapping mid-entry truncated a URL once and fetched the wrong page.
- Flutter widget limits are in [../flutter-on-ios/framework-traps.md](../flutter-on-ios/framework-traps.md).

**On Xcode 27.2, `idb` taps broke** (`SimulatorKit is required for HID interactions …
SimulatorKit.framework … does not exist`) and `describe-all` returned an empty tree (2026-11-18).

## Without taps

What worked when taps didn't:

- **Open a screen at launch** with a debug-only launch argument the app reads, e.g.
  `xcrun simctl launch <UDID> <bundle.id> --route=/settings`. Avoid `simctl openurl myapp://…`: it
  raised a system "Open in …?" prompt nothing could tap, cleared only by shutting the simulator down.
- **Set app state** by editing the app's preferences plist with the app terminated:
  `xcrun simctl get_app_container <UDID> <bundle.id> data`, then
  `Library/Preferences/<bundle.id>.plist` with `plutil -replace`. `simctl spawn … defaults write`
  wrote somewhere the app never read.
- **Seed data** in a local backend directly.
- A debug-only environment variable that makes the root view show a given screen.

## What the simulator can't tell you

Vision ML requests, real Foundation Models output (depending on the Mac), camera, and some audio
session behavior differ from a device. See
[../on-device-ai/INDEX.md](../on-device-ai/INDEX.md) and
[../audio-and-live-activities/audio-session.md](../audio-and-live-activities/audio-session.md).
