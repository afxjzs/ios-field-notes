# Exit code 0 is not a clean exit: read the crash report

Measured 2026-11-16, Xcode 27.2, iOS 27.3.

## Symptom

The app opened for about half a second and closed. `devicectl device process launch --console`
printed nothing and reported **exit code 0**. The app's own log was never written, so it died before
any app code ran.

## What to do

The phone keeps crash reports, and you can pull them without `sudo`:

```bash
xcrun devicectl device info files --device <UDID> --domain-type systemCrashLogs   # find <App>-<date>.ips
xcrun devicectl device copy from --device <UDID> --domain-type systemCrashLogs \
  --source <App>-<date>.ips --destination ./crash.ips
```

The `.ips` file is one JSON header line followed by a JSON body. Read the crashed thread's top
frames.

In this case the top frame was `UIApplicationEvaluateRuntimeIssueForNoSceneLifecycleAdoption`, with
`EXC_BREAKPOINT`: UIKit deliberately traps an app built with the iOS 27 SDK that hasn't adopted the
UIScene lifecycle. See
[../flutter-on-ios/uiscene-lifecycle-required.md](../flutter-on-ios/uiscene-lifecycle-required.md).
