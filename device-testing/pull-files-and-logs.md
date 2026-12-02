# Getting files and logs off the iPhone

Measured 2026-06 to 2026-11, iOS 26 and 27.

## Files from the app container

Release builds log very little. Have the app write its own log to a file in its container, then pull
it:

```bash
xcrun devicectl device copy from --device <UDID> \
  --domain-type appDataContainer --domain-identifier <bundle.id> \
  --source <relative/path/in/container> --destination <local/path>
```

- Uninstalling wipes the container; reinstalling over the same bundle id keeps it.
- **SwiftData / Core Data store:** pull the `.store`, `-wal` and `-shm` files together, then open
  with `sqlite3`. Without `-wal`, recent writes are missing.
- **UserDefaults / Flutter SharedPreferences:** `Library/Preferences/<bundle.id>.plist`. Extract only
  the key you need (`plutil -extract <key> raw -o - <file>`) and delete the copy. That file often
  holds session tokens; never print the whole thing.
- A flag-gated **pipeline trace** written to a file is the best tool for anything non-deterministic on
  device. See [../on-device-ai/instrument-and-evaluate.md](../on-device-ai/instrument-and-evaluate.md).

## The device's system log

Install rejections, a paired watch's install verdicts (`appconduitd`), and HealthKit's cross-device
handling (`healthd`) never reach a screen. They're in the iPhone's unified log:

```bash
sudo log collect --device-udid <hardware UDID> --last 30m --output ./device.logarchive
command log show ./device.logarchive \
  --predicate 'process == "<daemon>" AND eventMessage CONTAINS "<bundle.id>"' --style compact
```

- Needs `sudo`, so a person runs the first line.
- Use the **hardware** UDID (`0000…-…`), not the CoreDevice id.
- `command log` because `log` is a zsh builtin.
- It failed with `Device not configured (6)` while the phone was on Wi-Fi only and worked over a
  cable. One pair of attempts (2026-09-25), not a rule.
- **Collect before you restart anything.** A restart throws away the state the log would explain.

## sysdiagnose

`devicectl device sysdiagnose` refused on an iPhone 16 Pro, iOS 26.6, unlocked, tunnel up, every
other command working:

```
Acquired tunnel connection to device.
Enabling developer disk image services.
ERROR: The operation couldn't be completed. (CoreDeviceCLISupport.DiagnoseError error 0.)
```

It failed instantly, wrote zero bytes, and the shell reported **exit code 0**. `devicectl diagnose`
uses the same path. The on-device route works: hold both volume buttons and the side button about 1.5
seconds until the haptic, wait about 5 minutes, then Settings → Privacy & Security → Analytics &
Improvements → Analytics Data → `sysdiagnose_<date>.tar.gz` → Share → AirDrop.

## Screen recordings as bug reports

For a motion bug that lasts a fraction of a second, ask the person for an iPhone screen recording and
look at it before theorizing. Contact sheets with ffmpeg:

```bash
ffmpeg -i rec.mp4 -vf "fps=1,scale=200:-1,tile=10x2" sheet-%02d.png                 # overview
ffmpeg -ss <t> -t 2.5 -i rec.mp4 -vf "fps=12,scale=200:-1,tile=10x3" slow-%02d.png  # slow motion
```

Recordings show the person's real data and sometimes their photo library. Use them as evidence only.
