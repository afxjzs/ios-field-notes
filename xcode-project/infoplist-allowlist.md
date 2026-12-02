# `INFOPLIST_KEY_*` is an allowlist, not a type rule

Measured on Xcode 26.6, 2026-08.

## Symptom

An `INFOPLIST_KEY_*` build setting resolves fine under `-showBuildSettings`, but the key isn't in the
built app. No error, no warning. The app builds, installs and runs. A missing `UIBackgroundModes`
shows up hours later as "audio stops when the screen locks," which looks like an audio bug.

## Cause

The common version of this trap, "`INFOPLIST_KEY_*` doesn't work for array keys," is wrong. **Xcode
maps a fixed allowlist of known `INFOPLIST_KEY_*` settings into the generated Info.plist.** Anything
off the list is accepted silently and produces no key. Type is irrelevant:

| Build setting | Written as | In the built plist? |
|---|---|---|
| `INFOPLIST_KEY_CFBundleDisplayName` | string | yes, as a string |
| `INFOPLIST_KEY_UISupportedInterfaceOrientations` | space-separated string | **yes, as an array** |
| `INFOPLIST_KEY_WKWatchOnly` | `YES` | yes, as a boolean |
| `INFOPLIST_KEY_UIBackgroundModes` | space-separated string | **no key at all** |

`INFOPLIST_KEY_UIAppFonts` also produced no key in a different project on Xcode 26
([custom-fonts.md](custom-fonts.md)).

## Fix: a partial Info.plist, merged

Keep `GENERATE_INFOPLIST_FILE = YES` and point `INFOPLIST_FILE` at a small plist holding only the
keys the allowlist won't carry. Xcode merges the two.

```
GENERATE_INFOPLIST_FILE = YES;
INFOPLIST_FILE = "Config/<Target>-Info.plist";
```

Comment each key in that plist with why it lives there, or someone will "tidy" it back into a build
setting.

## Always verify against the built product

`-showBuildSettings` is not evidence. Check the built app, every time, as a step in your workflow:

```bash
plutil -extract UIBackgroundModes json -o - "<path>/<App>.app/Info.plist"
plutil -p "<path>/<App>.app/Info.plist" | grep -iE "<key1>|<key2>"
```
