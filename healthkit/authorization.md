# HealthKit authorization traps

iPhone 16 Pro (iOS 26/27), Series 5 (watchOS 10.6), 2026-09 to 2026-10.

## Asking about Workout Routes without Workouts crashes the app

`statusForAuthorizationRequest` (and `requestAuthorization`) with `HKSeriesType.workoutRoute()` but
without `HKObjectType.workoutType()` in the same request doesn't return an error. HealthKit throws an
**Objective-C exception** from `_throwIfParentTypeNotRequestedForSharing:types:`. Swift's `catch`
can't see it and the app aborts. It applied to a *read* request too, despite the method name.
Reproduced on phone, watch and simulator.

Any request or status check naming the route type must also name the workout type.

How it shipped: a diagnostic meant only to *observe* permissions asked about each type alone. It was
installed without being run once, and both apps crashed at their first Health check. The simulator has
real HealthKit and throws the same way: a two-minute test calling the code with the real type lists
would have caught it. Run new framework calls once before installing.

## "Sheet answered" is not "granted"

`getRequestStatusForAuthorization` / `statusForAuthorizationRequest` answers only whether a sheet
**would appear**. Apple's header says a request's success "does NOT indicate whether the application
was granted authorization." A launch check read "answered" as "granted," the run started, and
HealthKit refused **every** GPS batch for the whole run with "Not authorized."

Whether you may **write** a type is `authorizationStatus(for:)`, per type. Check both, log both, and
if a type you need is denied, say so before the user starts (for example: "Workout Routes is off; this
run will have no route").

## Installs and the other device's sheet turn Workout Routes off

Measured on the watch app, which writes workouts and routes:

- **A phone-only install** (watch app untouched) turned the watch's route permission from authorized
  to denied and its sheet back to unanswered. Workout permission survived. This happened after every
  install. Re-granting after each install is now a step in the install procedure.
- **It also reverted with no install.** The trigger, measured: answering the **phone's** Health sheet.
  After each of five alternating answers, the other device's route permission flipped back to
  unanswered within seconds. Workouts never flipped.
- The two apps asked differently: the phone only *reads* routes; the watch only *writes* them. Both
  asked on every open, so the sheets ping-ponged.
- **Inferred, not measured:** each answer saves a route authorization holding only what that device
  asked for, and pairing syncs it, erasing the other half. The prediction to test: both apps request
  routes with read **and** write.
- The watch's Settings showed every toggle on while the app found a type unanswered. The iPhone's
  Settings → Health listed one entry for the app with no Workout Routes in its write list.

Practical rules: ask on every foreground, check per type, and show the user what's off in words.

## Requesting write access is a privacy change

Scope write access to the target that writes. In our case only the watch saved workouts; the phone
requested `toShare: []`, and that read-only guarantee was documented. When that changed, the
disclosure (README, usage-description strings) shipped in the same commit.
