# Index

Start here. Each topic is a folder with its own `INDEX.md`, which maps symptoms to short files.
**Open only the topics that match your project and your problem.** If you're not building a watch
app, skip `apple-watch/` entirely.

| Topic | Read it if | Skip it if |
|---|---|---|
| [agent-habits/](agent-habits/INDEX.md) | You're an agent about to diagnose anything, or install on someone's phone. Read once per session. | Never skip; it's short. |
| [device-testing/](device-testing/INDEX.md) | You're putting a build on a physical iPhone, or pulling logs, crash reports or files off one | You only use the simulator |
| [xcode-project/](xcode-project/INDEX.md) | You're adding a target, setting Info.plist keys, editing `project.pbxproj`, or a build fails oddly | You haven't touched project settings and the build is fine |
| [simulator-and-tests/](simulator-and-tests/INDEX.md) | You run tests with `xcodebuild`, drive the simulator from a script, or no simulators appear | You don't test from the command line |
| [apple-watch/](apple-watch/INDEX.md) | The project has a watchOS app, or the iPhone talks to a paired watch | No watch involved |
| [healthkit/](healthkit/INDEX.md) | You use HealthKit, workout sessions, or WorkoutKit | No Health data |
| [audio-and-live-activities/](audio-and-live-activities/INDEX.md) | You play audio in the background, speak with `AVSpeechSynthesizer`, or show a Live Activity | Neither |
| [on-device-ai/](on-device-ai/INDEX.md) | You use Foundation Models (the on-device LLM), Vision OCR, or Vision feature prints | No on-device ML |
| [swiftdata/](swiftdata/INDEX.md) | You store data with SwiftData and are changing a model, a relationship or a default | No SwiftData, or no model changes |
| [flutter-on-ios/](flutter-on-ios/INDEX.md) | The app is Flutter | Native Swift app |
| [testflight/](testflight/INDEX.md) | You're uploading to TestFlight or assigning builds to testers | You only sideload |
| [templates/](templates/INDEX.md) | You want ready-made sideload/relaunch scripts or a commit guard for a public repo | — |

## How the files are written

- Every finding names the versions and date it was measured on. It's true of those versions.
- **Measured** and **inferred** are kept apart. "Not established" means nobody checked.
- Placeholders look like `<UDID>`, `<bundle.id>`, `<Scheme>`. Discover the real values; don't guess.
- These are one developer's notes from one set of devices. Re-check anything that matters.
