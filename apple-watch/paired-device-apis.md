# Paired-device APIs: success means sent, and `#available` checks the wrong device

iOS 26 ↔ watchOS 10, 2026-08 to 2026-10.

## A paired-device API that returns cleanly has told you nothing about the other device

This held for every one we tried:

- `startWatchApp`'s completion reported success on every attempt, including every failed launch.
- `startMirroringToCompanionDevice` returned and the watch logged "connected," while the phone's
  `healthd` never got the request. A working mirror leaves
  `[mirroring] HDRapportMessenger: Received request <HKMirroredWorkoutSession-startMirroring>` in the
  phone's log; the failed one left nothing.
- WorkoutKit's `schedule` returns `Void`, and reading the schedule back proves only that the **phone**
  recorded it ([../healthkit/workoutkit.md](../healthkit/workoutkit.md)).

No UI may describe phone-side state as watch state. Before concluding there's an app bug, check
whether the system is delivering at all.

An absence in a log is evidence only beside a presence: "nothing logged" meant something only after a
clean launch showed the line a working mirror leaves.

## `#available` describes this device, not the paired watch

A payload built on the phone is parsed by a watch that can be years older. `#available(iOS 18, *)`
says nothing about watchOS. Guarding a watchOS 11 field (`WorkoutStep.displayName`) with an iOS check
compiled cleanly, shipped, and **crashed and rebooted the watch**.

There's no language construct for "the paired device supports X." Cap anything the phone builds for
the watch at the oldest watchOS you support, and assert it in a test. Code that runs **on** the watch
is guarded by its deployment target; payloads built on the phone aren't. Never "just try" a newer
field on the watch.

## A wide OS gap can break delivery outright

Capping the payload is necessary, not sufficient. On iOS 26.6 ↔ watchOS 10.6.1, WorkoutKit's
scheduler accepted four workouts and delivered none, while Apple's preview sheet delivered the same
workout in minutes ([../healthkit/workoutkit.md](../healthkit/workoutkit.md)).

**When one route is dead, try the other.** Apple often has a programmatic path and a "present Apple's
own sheet" path. They're different mechanisms with different reliability. The sheet reports nothing
back, so your UI should say it can't confirm the result.
