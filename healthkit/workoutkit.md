# WorkoutKit: scheduling workouts onto the watch

iPhone 16 Pro (iOS 26.6) ↔ Apple Watch Series 5 (watchOS 10.6.1), 2026-08.

## `WorkoutScheduler` didn't deliver; the preview sheet did

- Four workouts scheduled with `WorkoutScheduler.schedule(_:at:)` **never reached the watch**. One sat
  undelivered for 26 hours. Two were workouts the watch had never seen.
- Radio state at send time made no difference (Wi-Fi and Bluetooth both off, both on). The queue
  didn't flush when connectivity returned.
- `removeAllWorkouts()` couldn't clear them either. The store accepted writes and then neither
  delivered nor forgot them.
- Permission was authorized, the Bluetooth link was alive, the payload was valid (Apple's sheet
  rendered it exactly).
- The same code had worked weeks earlier, so it's a state or OS-version failure, not logic.
- **The same workout added through `WorkoutPlan` + `.workoutPreview` (Apple's sheet) arrived in
  minutes.**

Before blaming your code, check whether the system delivers at all: schedule one item, wait past its
time, and see if it's still queued. Clear a jammed queue and retry with a single item before running
more tests on top of it.

## The preview route has no matching remove

A workout added through the sheet lands in the watch's own library, not your app's schedule.
`removeAllWorkouts()` and `remove(identifier:)` only touch what the app scheduled. Those workouts are
deleted by hand on the watch. Don't build a "clear what I sent" button for that route.

## `scheduledWorkouts` is the phone's list

`WorkoutScheduler.shared.scheduledWorkouts` is "all the workouts scheduled by your app," on the phone.

1. It can't see the watch. Reading it back proves the phone recorded it. Three UI sentences described
   it as watch state and sent the user hunting for a failed send that had succeeded.
2. It can't reach other apps' workouts or ones made on the watch.
3. `complete` means completed, not delivered. A delivered, never-performed workout stays `false`.

Delivery, when it worked, could lag by minutes.

## Other facts

- `ScheduledWorkoutPlan.date` is "when the workout should begin," an appointment. Scheduling at
  `Date()` asks for the minute already in progress. Whether watchOS hides past-dated workouts is not
  established.
- Re-sending built a new plan id each time and piled up copies. Remove the previous instance first.
- Delivered custom workouts appear under the activity (e.g. Outdoor Run) behind the three-dot menu,
  never on the main workout list. WorkoutKit has no API for placement.
- `WorkoutStep.displayName` (what Apple's voice would read at a step) is **watchOS 11+**. On watchOS
  10 there's no payload that makes Apple's Workout app name your phases, and setting it from the phone
  rebooted the watch ([../apple-watch/paired-device-apis.md](../apple-watch/paired-device-apis.md)).
  `WorkoutAlert` covers thresholds (heart rate, pace), not step names.
- Don't use WorkoutKit and your own watch workout together for the same run: both record a workout.
