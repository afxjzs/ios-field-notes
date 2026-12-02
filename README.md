# iOS field notes: building apps with an AI coding agent

My notes from building iOS apps with an AI coding agent (mostly Claude Code) driving Xcode, the
simulator, my iPhone and my Apple Watch. Each entry is something that cost real time, written down so
neither I nor the agent has to learn it twice.

I'm not a full-time iOS developer. Almost everything here came out of a session where the agent and I
were stuck, measured our way out, and wrote down what we found.

> **Your mileage may vary.** These are my personal learnings and experiences, not official guidance.
> Most entries were measured on one Mac, one iPhone and one older Apple Watch, on the Xcode and OS
> versions named next to them. Apple changes things every release, and a fix that worked for me may
> not apply to your setup. Entries separate what was measured from what was only inferred. Re-check
> anything that matters before you build on it.

## How it's organized

It's a kit, laid out so an agent only reads what it needs:

```
INDEX.md                 ← start here: every topic, with "read it if" / "skip it if"
  <topic>/INDEX.md       ← symptoms → files, for one topic
    <topic>/<finding>.md ← one short, self-contained finding
templates/               ← sideload/relaunch scripts, a commit guard, an agent-instructions snippet
```

If you're not building a watch app, `apple-watch/` never gets opened. A leaf file is usually one or
two screens long, so reading it whole is cheap.

## Topics

| Topic | What's in it |
|---|---|
| [agent-habits](agent-habits/INDEX.md) | How the agent's investigations went wrong, and the habits that fixed them |
| [device-testing](device-testing/INDEX.md) | Installing on an iPhone, locked phones, crash reports, pulling files and logs |
| [xcode-project](xcode-project/INDEX.md) | Info.plist keys that silently don't ship, `project.pbxproj`, compiler traps |
| [simulator-and-tests](simulator-and-tests/INDEX.md) | Missing simulators, hanging test runs, driving the simulator without taps |
| [apple-watch](apple-watch/INDEX.md) | Companion targets, silent install failures, launching from the phone, reaching the watch |
| [healthkit](healthkit/INDEX.md) | Authorization traps, WorkoutKit delivery, duplicate Health samples |
| [audio-and-live-activities](audio-and-live-activities/INDEX.md) | Background audio and ducking, speech timing, Live Activities in the background |
| [on-device-ai](on-device-ai/INDEX.md) | Foundation Models prompting and limits, Vision OCR, feature prints, pipeline design |
| [swiftdata](swiftdata/INDEX.md) | Downgrades that destroy data, migration tests, relationships, sentinel values |
| [flutter-on-ios](flutter-on-ios/INDEX.md) | Debug vs Release on device, UIScene on iOS 27, CocoaPods and Ruby |
| [testflight](testflight/INDEX.md) | Uploading with an API key, assigning builds to tester groups with the API |

## Where it came from

Four apps, built in 2026 on Xcode 26 and 27, iOS 26 and 27, and watchOS 10:

| App | Stack | What it taught |
|---|---|---|
| A shared grocery list | Flutter + Supabase, on-device receipt OCR and LLM | Flutter on iOS, Vision OCR, Foundation Models, TestFlight |
| A running app with a watchOS companion | SwiftUI, SwiftData, HealthKit, WorkoutKit | Apple Watch, HealthKit, background audio, Live Activities |
| A neighborhood-animal journal | SwiftUI, SwiftData, Vision, Foundation Models | Vision on the simulator, feature prints, fonts, hand-written project files |
| A recipe-to-grid converter | SwiftUI, SwiftData, Foundation Models | Guided generation, repairing model output, Swift Testing |

Identifiers from those projects (bundle ids, device ids, team ids, names) are replaced with
placeholders like `<UDID>` and `<bundle.id>`.

## Using it with your agent

Clone it somewhere stable and paste the block in
[templates/agent-instructions-snippet.md](templates/agent-instructions-snippet.md) into your agent's
instructions file (`CLAUDE.md`, `AGENTS.md`, or similar). It costs a few lines of context per
session; the agent opens the indexes only when it hits an iOS problem. Agents reading the repo
directly start at [AGENTS.md](AGENTS.md).

## Contributing

Corrections are welcome, especially "this changed in Xcode X." Open an issue or a PR and say what you
measured, and on which versions. New findings follow the same shape: one file, symptom first,
versions and date, then a line in the topic's `INDEX.md`.

## License

MIT, for the notes and the scripts. See [LICENSE](LICENSE).
