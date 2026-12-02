# Device testing: a physical iPhone

**Read this topic if** you're installing on a real iPhone, launching there, or getting logs, crash
reports or files back off it. **Skip it if** you only use the simulator. A paired watch is in
[../apple-watch/](../apple-watch/INDEX.md); Flutter-only device traps are in
[../flutter-on-ios/](../flutter-on-ios/INDEX.md).

| If you see / need | Read |
|---|---|
| Device shows `available (paired)` but commands time out; is it actually reachable? | [reachability.md](reachability.md) |
| `xcodebuild` waits minutes, then "Timed out waiting for all destinations" | [reachability.md](reachability.md) |
| Install and launch commands; launch fails `RequestDenied … Locked` | [install-and-launch.md](install-and-launch.md) |
| You "tested the fix" but the behavior is the old one | [install-and-launch.md](install-and-launch.md) |
| App won't open after first install, or stopped launching after a week | [install-and-launch.md](install-and-launch.md) |
| App opens for half a second and closes; `devicectl` says exit code 0 | [crash-reports.md](crash-reports.md) |
| Pull a file, a SwiftData store, or UserDefaults off the phone | [pull-files-and-logs.md](pull-files-and-logs.md) |
| The OS refused something and no screen says why | [pull-files-and-logs.md](pull-files-and-logs.md) |
| `devicectl device sysdiagnose` errors at once, writes 0 bytes, exits 0 | [pull-files-and-logs.md](pull-files-and-logs.md) |
| Design the app so failures on other people's phones can be read | [in-app-diagnostics.md](in-app-diagnostics.md) |
