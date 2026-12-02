# Install, launch, and confirm the build landed

Measured 2026-06 to 2026-11, iOS 26 and 27.

## Commands

```bash
xcrun devicectl device install app    --device <UDID> "<path/to/App.app>"
xcrun devicectl device process launch --device <UDID> <bundle.id>
```

Flutter does both with `flutter run --release -d <UDID>`. Build **Release** for manual device tests:
it launches standalone, and a Flutter Debug build often won't start on a device at all
([../flutter-on-ios/debug-builds-need-release.md](../flutter-on-ios/debug-builds-need-release.md)).
An app that launches to a frozen screen with no logs may be failing the debugger attach, not your
code.

If the binary didn't change, relaunch instead of rebuilding.

## The locked phone

The install works on a locked phone; the launch doesn't (`RequestDenied … Locked`, or CoreDevice
error 10003).

- **Ask for the unlock at the moment of install**, not when the person agrees to install. A clean
  Release build takes minutes and the phone auto-locks meanwhile.
- **If only the launch failed, relaunch.** The app is installed. Keep a one-line `relaunch.sh`
  ([../templates/](../templates/INDEX.md)).
- Agents: see [../agent-habits/working-with-a-human-tester.md](../agent-habits/working-with-a-human-tester.md)
  for how to ask so the person notices.

## Installing terminates the running app

If the app records something long-lived (a workout, a recording, a sync), installing kills it. Ask
whether the app is in use before installing. "Is the phone unlocked?" is a different question: a
phone can be unlocked, in a pocket, and eleven minutes into a run.

## Confirm the build landed

A failed or lock-aborted install leaves the **previous** build on the phone, and you test stale code.

- Look for explicit success: `devicectl` prints the launched PID; Flutter prints
  `Installing and launching…` and then its run banner.
- iOS can keep a running app on its old bundle after install. Force-quit, or launch with
  `--terminate-existing`.
- **Stamp every build with its own build number** and show it in the app (Settings → Version, or a
  line on the first screen), so you can check by looking:

  ```bash
  BUILD_NUMBER="$(date +%Y%m%d%H%M)"
  xcodebuild … CURRENT_PROJECT_VERSION="$BUILD_NUMBER" clean build
  ```

- After launch, check the process is still alive (`devicectl device info processes`) and no new
  crash report appeared ([crash-reports.md](crash-reports.md)). "Launched application" means the
  launch was sent.
- Keep an install log in the repo (date, commit, branch, what was verified). It answers "is what I'm
  holding the same as what's on disk?" without relying on memory.

## First install: trust and signing

A development-signed build won't launch until the user trusts the certificate: Settings → General →
VPN & Device Management → the developer → Trust. Free personal-team signing expires about 7 days
after install; re-sideload. A paid account lasts much longer.
