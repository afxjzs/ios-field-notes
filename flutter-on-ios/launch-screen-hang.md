# Stuck on the launch screen

Flutter, iOS 26/27, 2026-06 to 2026-11.

## Why it happens

Flutter shows the native launch screen until `runApp()` runs. If `main()` awaits several setup steps
first (a backend client, theme, saved state, auth) and one hangs or throws, the first frame never
draws and the app looks frozen.

## Number the steps

Print a marker **before** each awaited step in debug builds:

```dart
debugPrint('[main] 1/4 backend…');  await Backend.initialize();
debugPrint('[main] 2/4 theme…');    await AppTheme.initialize();
```

The last line printed is the step that hung. Also log each step's duration somewhere you can read
from a device.

- Hung on a network step: the device can't reach the server (VPN, SSL, slow network). Don't make a
  returning user wait on the network at startup; restore the saved session locally and check in the
  background.
- Hung on a saved-state step: common after an iOS update or simulator reset. Reset the simulator or
  reinstall the app.
- All steps printed and still blank: the problem is after `runApp()` (router, first screen).
- **None** printed on a device: probably the debug attach, not your code
  ([debug-builds-need-release.md](debug-builds-need-release.md)).

## Don't leave the launch image up on failure

If a step throws, catch it in `main()` and run a small error app showing the error with a Copy details
button, instead of never drawing a frame.

## Clean rebuild

```bash
cd ios && rm -rf Pods Podfile.lock && pod install --repo-update && cd ..
flutter clean && flutter pub get && flutter run
```
