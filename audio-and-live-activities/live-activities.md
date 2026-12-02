# Live Activities don't update from the background

iPhone 16 Pro, iOS 26.5, 2026-08-07. Confirmed over three instrumented device runs.

## Symptom

With the phone locked, the Lock Screen card still said "Run 1 of 3" well into run 3. Unlocking
corrected it, then it went stale again at the next boundary. Audio cues and the app's timer were on
time throughout, so the app was running and calling `update`.

## Cause

**`Activity.update(_:)` applies its content only while the app is in the foreground.** From the
background it returns normally, throws nothing, and discards the update. One update a few seconds
after backgrounding did land (a grace window).

How it was measured: after every `await activity.update(...)`, compare `activity.content.state` with
what was pushed, and log that with `UIApplication.shared.applicationState`. The read-back is reliable.

Ruled out: the timer, the `Task` (it completed in about 50 ms in the background), a stale activity
handle, the widget, and "only the first update applies." `NSSupportsLiveActivitiesFrequentUpdates`
with `frequentPushesEnabled == true` changed nothing.

## What worked

1. **Detect the drop.** `update` was fire-and-forget. Read the state back; if it didn't land, record it
   and surface it.
2. **Refresh on foreground unconditionally.** That's the one moment iOS reliably accepts an update.
3. **Design the card to need no updates.** `ProgressView(timerInterval:)` and
   `Text(timerInterval:)` / `Text(date, style: .timer)` animate on a locked Lock Screen with no
   updates. Put the **whole schedule** in the content state (an anchor date plus one duration per
   phase, to stay within the 4 KB budget) and draw one self-filling progress view per phase.
4. **Show only what stays true.** Phase name, round number and per-phase countdown were removed: they
   went stale and contradicted the workout. A per-phase countdown froze at 0:00 because its bounds
   moved every interval; the elapsed clock, anchored to the workout's fixed start, stayed right.
5. With nothing stale-prone left, `staleDate` became `nil`. An earlier `staleDate` at the phase end
   would have dimmed a correct card.

## Tried and dropped

A `LiveActivityIntent` refresh button on the card raised **the passcode screen** on tap, which
defeats refreshing without unlocking. `AudioPlaybackIntent` (exempt from that check) was considered
and dropped.

## What remains impossible here

Text that changes on a schedule (the current phase name) needs either APNs push updates (a server)
or real background execution. A mirrored watch workout session might grant the latter; that's
untested.

## A cleanup `Task` ended the new activity

Stale-activity cleanup was a detached `Task` that ran *after* the new activity was created, then ended
it. Do both in one ordered task, and move orphan cleanup to app launch.
