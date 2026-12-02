# Build commands, platforms, and Xcode updates

Xcode 26 and 27, 2026.

## Embedding a watch app blocks the whole scheme without the platform

Once an iOS scheme embeds a watch app, every scheme action, `xcodebuild test` included, needs the
watchOS platform:

```
error: This scheme builds an embedded Apple Watch app.
       watchOS <version> must be installed in order to test the scheme
```

The SDK isn't enough; check the runtime:

```bash
xcodebuild -showsdks | grep -i watch        # SDK: may be present
xcrun simctl list runtimes | grep -i watch  # runtime: often empty
xcodebuild -downloadPlatform watchOS        # several GB
```

Install it before you add the embed phase.

## Build one target without the scheme

```bash
xcodebuild -project <P>.xcodeproj -target "<Target Name>" \
  -configuration Release -sdk watchos<ver> CODE_SIGNING_ALLOWED=NO build
```

- `-target` skips scheme-level destination validation.
- `-derivedDataPath` requires `-scheme`; leave it out, or you get
  `error: The flag -scheme, -testProductsPath, or -xctestrun is required when specifying -derivedDataPath`.
- Output goes to `build/<Configuration>-<sdk>/`.
- `CODE_SIGNING_ALLOWED=NO` keeps a provisioning problem from hiding a compile problem.
- `ProcessInfoPlistFile … <your plist>` in the log confirms which plist was used.

## After an Xcode update

- **No simulator destinations at all:** the matching simulator platform is missing. See
  [../simulator-and-tests/no-simulators-after-xcode-update.md](../simulator-and-tests/no-simulators-after-xcode-update.md).
- **"Simulator device support disabled":** run `xcodebuild -runFirstLaunch`. Needed after both the
  Xcode 27.1 and 27.2 updates (2026-10).

## Reference

```bash
xcodebuild -list -project <P>.xcodeproj
xcodebuild -showsdks
xcrun simctl list runtimes
xcodebuild -downloadPlatform iOS    # or watchOS
xcodebuild -runFirstLaunch
```
