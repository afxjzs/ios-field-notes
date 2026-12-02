# Launching the watch app from the iPhone

Series 5, watchOS 10.6.2, 2026-09-29.

## Symptom

`HKHealthStore.startWatchApp(toHandle:)` returns success. The watch app never launches.

## Cause

watchOS has its own background-modes key. The watch app declared `workout-processing` only under
`UIBackgroundModes`. The request reached the watch: the phone's `healthd` logged
`Starting workout app <bundle id> on watch` and received the watch's `Start Workout App response`
0.38 s later. watchOS still never launched the app; the watch's own log recorded no process start and
no `handle(_:)` call.

## Fix

Add `WKBackgroundModes` = `["workout-processing"]` to the watch app's Info.plist. It was the only
change in the build that launched. Xcode's watch Background Modes capability writes this key; a
hand-written plist is how it goes missing. A session started from the watch's own UI worked without
it, which is why it can look fine in testing.

## Checking that the launch reached the watch

```bash
command log show ./phone.logarchive \
  --predicate 'process == "healthd" AND eventMessage CONTAINS[c] "Start Workout App"' --style compact
```

(`log collect` steps are in [install-failures.md](install-failures.md).)

## Success means sent

`startWatchApp`'s completion arrived before the watch's reply, and reported success on every attempt,
including all the ones where nothing launched. Use a timeout on the phone and say what happened. See
[paired-device-apis.md](paired-device-apis.md).
