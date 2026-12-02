# Flutter on iOS

**Read this topic if** the app is Flutter and you're building, running or debugging it on iOS.
**Skip it if** the app is native Swift.

Measured with Flutter versions from mid-2026 through 3.50, Xcode 26 and 27, iOS 26 and 27, 2026-06 to 2026-11.

| If you see / need | Read |
|---|---|
| Debug build hangs on device: "Unable to flip between RX and RW memory protection," `isolate=(nil)` | [debug-builds-need-release.md](debug-builds-need-release.md) |
| App opens for half a second and closes on iOS 27 | [uiscene-lifecycle-required.md](uiscene-lifecycle-required.md) |
| Stuck on the launch screen | [launch-screen-hang.md](launch-screen-hang.md) |
| "CocoaPods not installed or not in valid state" | [cocoapods-and-ruby.md](cocoapods-and-ruby.md) |
| Plugins via Swift Package Manager and CocoaPods at once | [cocoapods-and-ruby.md](cocoapods-and-ruby.md) |
| A toggle snaps back; `setState` seems to do nothing | [framework-traps.md](framework-traps.md) |
| SnackBar with an action never goes away; its button does nothing | [framework-traps.md](framework-traps.md) |
| GitHub rejects the push: file over 100 MB in `build/` | [framework-traps.md](framework-traps.md) |
| Simulators missing, or "Simulator cannot be opened" | [../simulator-and-tests/no-simulators-after-xcode-update.md](../simulator-and-tests/no-simulators-after-xcode-update.md) |
