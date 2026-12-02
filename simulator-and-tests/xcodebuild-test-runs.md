# Reliable `xcodebuild test` runs

Xcode 26 and 27, iPhone 17 Pro simulator, 2026-07 to 2026-10.

## Cycle the simulator before a full run

Without a fresh boot, the test runner sometimes hung about 400 s and reported
`The test runner hung before establishing connection`, with no `Executed N tests` line. Once,
`xcodebuild` sat at 0% CPU for three minutes after `PruneExplicitPrecompiledModules` and never reached
the runner. A grep for results returned nothing, which looks like a clean run.

```bash
xcrun simctl shutdown <UDID>
xcrun simctl boot <UDID>
xcrun simctl bootstatus <UDID>
```

The cycle costs about ten seconds. It lowers the hang rate, not to zero. A claim that a freshly cycled
simulator made the suite take minutes didn't reproduce; it traced to one slow test, since deleted.

While iterating, `-only-testing:<Target>/<Suite>` runs just what you're changing. Run everything
before committing.

## Read the right line

- **`Executed N tests, with M failures`** says whether the suite ran. Not the banner, not the exit code.
- A log can hold `** TEST SUCCEEDED **` and then `** TEST FAILED **`: the suite passed, then a second
  attempt hung, making the exit code 65. Read the whole tail. One exit 65 under a full green suite
  isn't evidence of a broken change; re-run before believing it.
- Passcode-protected device errors fill these logs and are noise. A real failure can sit in the same
  log, so keep reading.
- Swift Testing reports `Test run with N tests`; the legacy `Executed 0 tests` line beside it is
  expected.

## Don't let the shell hide the exit code

`xcodebuild test … > log 2>&1; echo "exit=$?"` reported 0 for a failed run, because a later command's
status replaced it. Piping through `tail` does the same. Run the command alone, or use
`set -o pipefail`, and read its own exit code.

## `-quiet` and `.xcresult`

`-quiet` prints no pass/fail detail. Read the verdict from the newest result bundle:

```bash
xcrun xcresulttool get test-results summary --path <DerivedData>/Logs/Test/<run>.xcresult --compact
```

Keep `-derivedDataPath` outside the repo (a scratch folder) so it doesn't end up committed.

## Tests that can't fail

A test that passed on success **and** on any error was removed; it also took up to several minutes.
Before keeping a test, check it can fail: break the code on purpose once.
