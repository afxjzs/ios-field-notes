# Background audio, speech, and Live Activities

**Read this topic if** the app plays audio with the screen locked, speaks with
`AVSpeechSynthesizer`, ducks other apps' audio, or shows a Live Activity. **Skip it if** none of
those.

Measured on iPhone 16 Pro, iOS 26.5, with AirPods, 2026-08.

| If you see / need | Read |
|---|---|
| Audio works in the foreground, goes silent when locked | [audio-session.md](audio-session.md) |
| `setCategory` fails with `paramErr (-50)` on device, works on the simulator | [audio-session.md](audio-session.md) |
| Duck a podcast or video per cue without pausing it; Bluetooth option choices | [audio-session.md](audio-session.md) |
| Spoken cues drift late when several are close together | [audio-session.md](audio-session.md) |
| Live Activity shows stale content while the app is in the background | [live-activities.md](live-activities.md) |
| A Live Activity got ended right after it started | [live-activities.md](live-activities.md) |
