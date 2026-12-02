# CocoaPods and Ruby

macOS with Homebrew and chruby, 2026-07-07. Flutter 3.50 note from 2026-11-16.

## "CocoaPods not installed or not in valid state"

iOS builds failed with "CocoaPods is installed but broken… Error: CocoaPods not installed or not in
valid state," even with `ios/Pods/` present. Two causes stacked:

1. **Homebrew upgraded Ruby to 4.0**, which broke Homebrew's `pod`: Ruby 4.0 removed stdlib gems
   (`mutex_m` and more). Installing them one at a time was whack-a-mole.
2. **`GEM_HOME` / `GEM_PATH` were exported globally** (by chruby) pointing at a Ruby 3.0 gem home that
   had picked up Ruby-4-era gem versions with C extensions built for the wrong Ruby. So `gem` and `pod`
   failed for **every** Ruby through the leaked environment.

Diagnosis:

```bash
env -u GEM_HOME -u GEM_PATH ~/.rubies/ruby-<ver>/bin/gem --version   # works
gem --version                                                       # fails → environment pollution
```

Fix that didn't disturb the global setup:

```bash
env -u GEM_HOME -u GEM_PATH ~/.rubies/ruby-<ver>/bin/gem install cocoapods --no-document
env -u GEM_HOME -u GEM_PATH bash /abs/path/to/scripts/sideload.sh
```

Why it showed up in a fresh git worktree: no `ios/Pods/`, so Flutter ran `pod install`. Copying
`Pods/` from another checkout with the same lockfile skips the install, but Flutter still validates
the `pod` tool during the Xcode build, so `pod` itself has to work.

## Swift Package Manager and CocoaPods together

From Flutter 3.50, plugins that support Swift Package Manager are integrated that way and the rest
through CocoaPods. A build then depends on both `ios/Podfile.lock` and the Xcode project's package
references. `ios/Flutter/ephemeral/` is generated; ignore it in git.

## Deployment target in three places

A Flutter iOS deployment target is set in three places that must agree:
`IPHONEOS_DEPLOYMENT_TARGET` in `project.pbxproj` (every build configuration), `platform :ios` in the
`Podfile`, and `MinimumOSVersion` in `ios/Flutter/AppFrameworkInfo.plist`. Xcode 27.2 builds only for
iOS 15 and up.

On Apple Silicon, leave `arm64` enabled for the simulator (don't add `EXCLUDED_ARCHS` for it in the
Podfile).
