# HealthKit and workouts

**Read this topic if** you request HealthKit authorization, record workouts or routes, read Health
samples, or use WorkoutKit. **Skip it if** the app has no Health data.

Measured on iPhone 16 Pro (iOS 26/27) and Apple Watch Series 5 (watchOS 10.6), 2026-08 to 2026-10.

| If you see / need | Read |
|---|---|
| App aborts on a HealthKit authorization or status call; Swift `catch` didn't catch it | [authorization.md](authorization.md) |
| "Authorized" at launch, then every write refused "Not authorized" | [authorization.md](authorization.md) |
| Workout Routes permission turns itself off; Health sheets keep reappearing on phone and watch | [authorization.md](authorization.md) |
| `WorkoutScheduler.schedule` accepted workouts that never reach the watch | [workoutkit.md](workoutkit.md) |
| Where scheduled workouts appear on the watch; how to remove them | [workoutkit.md](workoutkit.md) |
| Summed distance is too high, by a different amount each run | [samples.md](samples.md) |
