# Simulator and command-line tests

**Read this topic if** you run tests with `xcodebuild`, script the simulator, take screenshots without
tapping, or no simulators show up. **Skip it if** you only test by hand in Xcode.

Xcode 26 and 27, iPhone 17 Pro simulator, 2026-06 to 2026-11.

| If you see / need | Read |
|---|---|
| No simulator destinations at all; "iOS X is not installed" | [no-simulators-after-xcode-update.md](no-simulators-after-xcode-update.md) |
| "Simulator cannot be opened because of a problem"; app runs but no window | [no-simulators-after-xcode-update.md](no-simulators-after-xcode-update.md) |
| "The test runner hung before establishing connection"; no `Executed N tests` line | [xcodebuild-test-runs.md](xcodebuild-test-runs.md) |
| Log says `TEST SUCCEEDED` and then `TEST FAILED`; exit 65 after a green suite | [xcodebuild-test-runs.md](xcodebuild-test-runs.md) |
| `-quiet` hides results; reading the verdict from `.xcresult` | [xcodebuild-test-runs.md](xcodebuild-test-runs.md) |
| Every Swift Testing test "crashed with signal trap" at once | [swift-testing.md](swift-testing.md) |
| Drive the simulator: taps, open a screen, set state, screenshots | [driving-the-simulator.md](driving-the-simulator.md) |
| `idb` taps fail with "SimulatorKit is required for HID interactions" | [driving-the-simulator.md](driving-the-simulator.md) |
| Vision ML or Foundation Models behave differently on the simulator | [../on-device-ai/INDEX.md](../on-device-ai/INDEX.md) |
| `AVAudioSession` options accepted on the simulator, rejected on device | [../audio-and-live-activities/audio-session.md](../audio-and-live-activities/audio-session.md) |
