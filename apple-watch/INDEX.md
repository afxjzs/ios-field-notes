# Apple Watch: a watchOS companion app

**Read this topic if** the project has a watchOS app, or the iPhone app sends anything to a paired
watch. **Skip it if** there's no watch involved.

Measured mostly on an **Apple Watch Series 5 (watchOS 10.6.x)** paired to an **iPhone 16 Pro (iOS 26
and 27)**, August to October 2026. A Series 5 can't go past watchOS 10, so the phone/watch OS gap was
wide. Newer watches may behave better. In this project **the Mac never once reached the watch**, and
everything below still worked through the phone.

| If you see / need | Read |
|---|---|
| "A connection to this device could not be established" | [reachability-ping-first.md](reachability-ping-first.md) |
| Watch is `available (paired)` but every `devicectl` command times out | [reachability-ping-first.md](reachability-ping-first.md) |
| Adding the watch target; wizard dropdown shows `None`; watch app installs as a second app | [companion-target-setup.md](companion-target-setup.md) |
| "This app could not be installed at this time." | [companion-target-setup.md](companion-target-setup.md) |
| Install ring fills, then turns back into "Install" with no message | [install-failures.md](install-failures.md) |
| `0xe8008015`, `0xe8008017`, "not acknowledged in 60 seconds" | [install-failures.md](install-failures.md) |
| No Developer Mode row on the watch | [install-failures.md](install-failures.md) |
| `startWatchApp` succeeds, the watch app never launches | [launch-from-phone.md](launch-from-phone.md) |
| An API said success, nothing happened on the watch | [paired-device-apis.md](paired-device-apis.md) |
| Watch crashed and rebooted after a payload from the phone | [paired-device-apis.md](paired-device-apis.md) |
| Need logs from a watch your tools can't reach | [remote-diagnostics.md](remote-diagnostics.md) |
| Workout session lifetime, duplicate starts, `WCSession` latency and lost messages | [workout-sessions.md](workout-sessions.md) |
| Should spoken cues come from the phone or the watch? | [workout-sessions.md](workout-sessions.md) |

HealthKit permissions and WorkoutKit are in [../healthkit/](../healthkit/INDEX.md).
