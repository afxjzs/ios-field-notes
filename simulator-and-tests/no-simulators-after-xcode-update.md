# No simulators after an Xcode update, and two Xcodes

Xcode 26.5 (2026-06-05), and Xcode 27.1/27.2 (2026-10).

## No simulator destinations at all

`flutter run`, `xcodebuild build` and `xcodebuild -showdestinations` failed in under a second:

```
Unable to find a destination matching the provided destination specifier: { id:<sim-udid> }
Ineligible destinations for the "Runner" scheme:
  { platform:iOS, ... error:iOS 26.5 is not installed. Please download and install the platform... }
```

**Zero** simulator destinations were listed, not even the generic placeholder, though simulators were
booted and older runtimes (26.0/26.2/26.4) were installed.

Ruled out: a stale cache (restarting CoreSimulator didn't help), the project's `SUPPORTED_PLATFORMS`,
a missing SDK (`-showsdks` listed it), Flutter itself.

**Cause:** Xcode 26.5's matching iOS 26.5 simulator **platform** wasn't installed. The destination
resolver needs it to list any simulator; older runtimes don't count. An Xcode update doesn't always
download it. The error text was literal.

```bash
xcodebuild -downloadPlatform iOS    # ~10.6 GB; only adds the platform
```

When no destinations appear (as opposed to one failing), suspect a missing platform before project
settings. After Xcode 27.1 and 27.2, the symptom was "Simulator device support disabled," fixed by
`xcodebuild -runFirstLaunch`.

## Two Xcodes: the wrong Simulator.app

`flutter run` built, booted the simulator, printed every startup step and a VM service URL, but no
window appeared. Opening Simulator by hand showed "Simulator cannot be opened because of a problem."

With a stable and a beta Xcode installed, `xcode-select` pointed at the stable one, which booted the
device headlessly. Opening "Simulator" by name let Launch Services pick the **beta's** Simulator.app.

```bash
osascript -e 'quit app "Simulator"'
open "$(xcode-select -p)/Applications/Simulator.app"    # not `open -a Simulator`
xcrun simctl list devices booted
```

Booting a device (`simctl boot`, `flutter run`) never opens the window by itself. Quitting the window
doesn't shut the device down.
