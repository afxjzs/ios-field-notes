# Is the device reachable? And build for a generic device

Measured 2026-08 to 2026-09, Xcode 26 and 27, iPhone 16 Pro.

## `available (paired)` is cached

`xcrun devicectl list devices` reads CoreDevice's registry, so a device that can't be reached at all
still prints `available (paired)`. So does `devicectl device info details`, which returns cached OS
version and pairing state for a device whose every real command times out.

Test with a command that needs a live tunnel. `lockState` is the cheapest:

```bash
xcrun devicectl device info lockState --device <UDID>
```

A reachable device prints `Acquired tunnel connection to device.` in well under a second. An
unreachable one fails with `CoreDeviceError error 4000` wrapping `NSPOSIXErrorDomain error 60`.
Run it against a known-good device at the same time: the pair tells you whether your tooling is
broken or the device is unreachable.

Ids: `devicectl` shows a CoreDevice id; the developer portal and `log collect` want the hardware UDID
(`0000…-…`). Both work in `devicectl` commands.

## Build for `generic/platform=iOS`

Build with `-destination 'generic/platform=iOS'`, not `id=<UDID>`. With an `id=` destination,
`xcodebuild` waits for that phone to become available. A passcode-locked phone won't mount the
developer disk image, so after a couple of minutes you get
`Timed out waiting for all destinations matching the provided destination specifier to become available`,
which looks like a project problem. Device availability also flaps on its own. A generic build needs
no device; only install and launch do, and there a locked phone says so plainly. (2026-09-07)

```bash
xcodebuild -scheme <Scheme> -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath ./build build
```
