# Health samples: duplicate sources

Measured on a real export, iPhone + Apple Watch, 2026-10-03.

## The iPhone writes a second distance series inside most runs

Inside most running workouts' time windows there were **two** `distanceWalkingRunning` series: the
watch's and the iPhone's. The watch's samples summed to the workout's `totalDistance` exactly, in
every run that had distance. The iPhone's were a partial second copy, short by anywhere from a few
percent to more than half.

**Summing distance over a time window from every source double-counts**, by an amount that changes
run to run. Plausible numbers, no error. Pace and anything per heartbeat would be wrong. Heart rate
can have more sources too (a ring, for example).

What we did: ask HealthKit for the samples associated with the matched workout, not for a time
window. Not yet verified on device that this returns exactly the watch's samples; the exact match
between the watch's sum and the workout total makes it likely.

## Your own boundaries beat Lap presses

Per-leg analysis worked entirely from the app's own phase timestamps sliced against sample times.
The watch's Lap markers landed seconds to most of a minute late (whenever the runner reached the
button), so the app's boundaries were the better record.

## Paused intervals

If your timer shifts a phase's start forward by the paused time so durations stay right, its
recorded window overlaps the pause. Anything asking what happened **between** two timestamps (heart
rate per leg) must use the active windows, not the stored start and end.
