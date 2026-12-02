# `AVAudioSession` for cues over other apps' audio

iPhone 16 Pro, iOS 26.5, AirPods, 2026-08-07 to 2026-08-14.

## One bad option fails the whole `setCategory`

`.allowAirPlay` (play-and-record only) and `.allowBluetoothA2DP` (implicitly on and not settable for
`.playback`) were passed to a `.playback` session. On the device, `setCategory` failed with
`paramErr (-50)`, so the category was never applied and the session stayed on the default
`.soloAmbient`. That doesn't play in the background, is silenced by the Ring/Silent switch, and
interrupts other audio instead of ducking it.

**The simulator accepted the same option set**, and cues still sounded in the foreground, so hearing
them proved nothing. Check the `setCategory` result, show "background capable: yes/no" on a debug
screen, and test with the phone locked.

Also confirm `UIBackgroundModes` contains `audio` **in the built app**
([../xcode-project/infoplist-allowlist.md](../xcode-project/infoplist-allowlist.md)). One build
silently lacked it.

## Ducking per cue, not per session

- `.allowBluetooth` is deprecated, and its replacement `.allowBluetoothHFP` selects the *call*
  profile, dropping AirPods to mono call quality. `.playback` already routes over A2DP.
- `.interruptSpokenAudioAndMixWithOthers` pauses spoken audio (podcasts) until the session
  deactivates. If the session must stay active for the whole workout, that leaves the podcast paused
  the whole time.
- What worked: keep the session active, and apply `.duckOthers` **per cue**, so other audio dips only
  while a cue plays. Confirmed by ear against a streaming video, phone locked.

**A way to prove "never paused" without trusting your ears:** photograph the Lock Screen a few times
and compare the other app's playback position against your own elapsed clock. Ducking keeps the
transport running, so the deltas match to the second (they did: +25 s / +25 s, +29 s / +29 s). A pause
leaves a deficit.

**Silence against an idle route isn't evidence.** A first test heard nothing because the AirPods had
gone dormant with no audio flowing. Start other media first, then test.

## Speech queues serially; your schedule doesn't know

`AVSpeechSynthesizer.speak()` queues: it never drops or interrupts an utterance. A timer that lays
cues on a timeline assuming instant playback drifts when an utterance runs longer than the gap to the
next cue. Five cues in the last five seconds of an interval ("Walk in 5", "3", "2", "1", "Walk") came
out unevenly spaced and late.

The scheduler's log showed every cue on time, because it logged handing the cue to the audio layer.
**A log that can't observe the output stage isn't measuring what the user hears.**

Mitigations: don't play a tone *and* an utterance per cue (doubles queue pressure); thin out dense
cues. The real fix is a scheduler that knows the synthesizer's backlog and drops a cue that would
arrive late.

## Changing a default doesn't change existing users

A default read through `UserDefaults` returns the stored value whenever one exists. Changing the
default in code only reaches installs that never touched the setting. Say so in release notes rather
than claiming the behavior changed.
