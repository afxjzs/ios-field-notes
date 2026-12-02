# Verify the artifact, not the status

2026-06 to 2026-10.

## Exit codes and banners lie

- `xcodebuild test … > log 2>&1; echo "exit=$?"` reported exit 0 for a failed run: the `echo`'s
  status replaced `xcodebuild`'s. Piping through `tail` does the same. Run the command alone and read
  its own exit code.
- `devicectl device sysdiagnose` printed `ERROR`, wrote zero bytes, and exited 0.
- `devicectl device process launch` reported exit code 0 for an app that crashed half a second in.
- A test log held `TEST SUCCEEDED` followed by `TEST FAILED`.

Check the thing the claim is about: the file exists and has plausible content, the `Executed N tests`
line, the crash-report folder, the process list.

## Check the artifact the claim is about

- `codesign --verify --deep` on the **outer** app was reported as meaning the nested watch app was
  fine. It wasn't, and the watch rejected it. Verify the nested bundle directly.
- `-showBuildSettings` showed an Info.plist key that the built app didn't contain. Check the built
  plist.
- "Merged and tests green" said nothing about a feature whose value lived in a database function that
  hadn't been deployed.

## Tests that measure nothing

- A migration test passed because its "old" schema was identical to the new one. It was then quoted to
  the user as evidence their data would migrate safely. A careful caveat about what it did and didn't
  prove made it look rigorous. **Assert the premise**: check the setup is what the test assumes.
  Check the apparatus before writing about the findings.
- A test that passes on success and on any error can't fail. Break the code once and watch it go red.
- "361 tests pass" described a build that crashed at launch, because no test reached the new code.
  Say what ran the new lines.

## Run new framework calls once before installing

A diagnostic meant only to observe HealthKit permissions threw an Objective-C exception and crashed
both apps at launch. "No behavior change" described the intent; calling a framework with new arguments
is a behavior. The simulator would have shown it in two minutes.

## Write status from what happened

A summary, checklist or ✓ line must come from output you read, not from what you intended to do. An
install log row says "verified" only if a command's output said so.
