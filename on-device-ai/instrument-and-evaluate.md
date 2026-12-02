# Instrument before you guess; evaluate on real inputs

iOS 26, release builds on device, 2026-06 to 2026-08.

## A pipeline trace in a file

The highest-leverage move on a non-deterministic pipeline was a **flag-gated, file-based trace**:
every stage (OCR, model output, matching, dedup, final) appended to a file in the app container,
pulled with `devicectl device copy from`
([../device-testing/pull-files-and-logs.md](../device-testing/pull-files-and-logs.md)). "Is it
merging? dropping? a dedup bug?" became a 30-second read, and every later fix was aimed by the trace.
Build it as soon as you're guessing about something you can't attach a debugger to.

## Check the trace's format against the code that writes it

The trace printed boxes as `@(left,top) WxH`. Two agents in a row read it as `@(top,left) HxW`,
which "un-rotated" rotated data and produced a convincing phantom ("tests give 10, device gives 0, must
be a stale build"). Reading the formatter ended it. Before replaying a trace, map the format from the
writer, and sanity-check shapes (a name's box is wide and short).

## An eval can skip the code under test

A dataset eval reported 99% recall, but its fixtures had the price fused into the line text with no
word-level boxes, so it **never ran the geometry filter** that failed on device. An eval covers what
its fixtures exercise, not what its name says. Confirm the failing path is actually hit.

## A golden set, run on the device

The recipe app kept a list of 10 real URLs with per-URL notes, and a debug-only "Run golden eval"
action that ran all of them through the real pipeline on the phone and wrote results to a JSON file
in the container, pulled and scored on the Mac. Run 1 scored 4/10; two mechanical fixes made it 6/10.
Change one thing per run.

A test pinned the URL list in the doc and the list in code together.

Sites serve different content per User-Agent: one served a non-recipe shell to the app while desktop
`curl` got full structured data. Vet golden inputs with the app's own User-Agent.

## Real inputs are private

Receipt photos, run data and screen recordings hold real personal data. Use them as evidence and keep
them out of fixtures, docs and commits. Invent example values
([../agent-habits/public-repo-hygiene.md](../agent-habits/public-repo-hygiene.md)).
