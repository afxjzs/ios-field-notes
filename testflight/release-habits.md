# Release habits

2026-06 to 2026-08.

- **Sideload while iterating; TestFlight for releases.** With one main tester and a cabled phone, a
  Release sideload takes a minute or two
  ([../device-testing/install-and-launch.md](../device-testing/install-and-launch.md)). An upload,
  processing, and group assignment take much longer.
- **Upload only from the branch that represents TestFlight.** Merge first, then build and upload, so
  that branch always matches what testers have. The version and build-number bump rides in the same
  merge.
- **Keep the app's version in one place, or test that the copies agree.** A diagnostics screen
  repeated the version from `pubspec.yaml`; a test failed when they differed.
