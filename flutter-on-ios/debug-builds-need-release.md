# Debug builds won't start on a physical iPhone: use `--release`

Dart VM 3.8 (from the log), physical iPhone on iOS 26, 2026-06-22.

## Symptom

`flutter run -d <device>` built and signed, then failed to start the debug session:
`Error starting debug session in Xcode: Failed to find project Runner: Error: Can't get object`.
Running from Xcode installed and launched, but the app sat on the launch screen. The console showed:

```
error: Unable to flip between RX and RW memory protection on pages
... comp=no, sim=no ... isolate=(nil) ... isolate_instructions=0
```

No app startup logs printed, so it died before `main()`.

## Cause

Flutter Debug runs Dart with a JIT, which has to flip memory pages between writable and executable.
iOS allows that only for a process a debugger has attached to. The attach failed, so the VM never
started.

## Fix

For a manual test on a device, run Release (compiled ahead of time, no JIT):

```bash
flutter run --release -d <device-id>
```

You lose hot reload and the debug console. Making the attach work may need Terminal → Xcode under
Settings → Privacy & Security → Automation, or the project open in Xcode; for a functional check,
`--release` is the quick path. For logs in Release, write them to a file
([../device-testing/pull-files-and-logs.md](../device-testing/pull-files-and-logs.md)).

How to tell it apart from a startup hang: this one prints none of your app's startup markers
([launch-screen-hang.md](launch-screen-hang.md)).
