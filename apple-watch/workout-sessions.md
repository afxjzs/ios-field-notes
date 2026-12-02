# Workout sessions, `WCSession`, and where audio should live

Series 5, watchOS 10.6, iPhone 16 Pro, 2026-09 to 2026-10.

## An `HKWorkoutSession` keeps the app running

With a session running, the watch app kept ticking with the screen off: worst gap between one-second
ticks was 1.1 s over 2.5 minutes, wrist still, and none over 2.5 s in any run.

## Guard against a second start

A start handler checked `isRunning` before its first `await` and set it only after the session began,
so two starts got through: a retry from the phone arrived while the first start waited on a Health
permission sheet. Every log line in the start sequence appeared twice. The app kept a reference to one
session; nothing ended the other. The replaced status timer wasn't invalidated either.

watchOS still held the lost session: after a force-quit it relaunched the app into
`handleActiveWorkoutRecovery`, which only logged a line. The next run's mirroring silently failed;
the leftover session most likely held the mirroring channel (inferred, not measured). End, force-quit
and a watch restart cleared it.

Set the in-progress flag before the first `await`, invalidate timers you replace, and actually recover
sessions in `handleActiveWorkoutRecovery`.

## `WCSession`

- **The first message on a fresh link is slow:** 1.71 s, against a 0.13 s median once warm. If you
  estimate latency, take the minimum of a few pings, not one sample.
- **Sends fail and nothing retries them.** One "Remote device is unreachable" left the watch showing
  the previous phase for a whole leg of a run, while the phone said the watch was recording. Mark a
  message unsent, say so on screen, and resend once the link proves it's back.
- Two devices that round a countdown differently disagree by up to a second. Pick one rule for both.

## Route builder

A route builder from `seriesBuilder(for:)` is finished by the workout builder. Calling `finishRoute`
on it fails with "This route builder is attached to a workout builder and will be finished with the
workout builder." The route still saves.

## A saved workout's screen should stop

After the watch saved and stopped its session, its run screen kept counting the cooldown up and read
as a workout still in progress. Freeze it and say "Workout saved."

## AirPods follow one source

AirPods play from one device at a time. If the user's podcast plays from the phone, the AirPods are
on the phone, and anything spoken on the watch, Apple's Workout app included, isn't heard. In our
case that decided the architecture: spoken cues stayed on the phone
([../audio-and-live-activities/](../audio-and-live-activities/INDEX.md)), and the watch's job was to
record and to remove the second tap.
