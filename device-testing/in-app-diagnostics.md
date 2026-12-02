# Build diagnostics into the app

From a Flutter + Supabase app with outside testers, 2026-11. The pattern is framework-independent.

## Why

A tester's app hung on a slow connection behind a bare spinner. They couldn't say what went wrong,
and nothing was recorded, so there was nothing to debug from. Later, errors that *were* collected sat
unread for eleven days because nobody was told about them.

## What worked

- **No screen spins forever.** Every load says what it's loading ("Loading your stores…"), then how
  long it has been, with Try again. On failure it shows the real cause, not "something went wrong."
- **A bounded on-device error log** (a few hundred entries in UserDefaults), readable and copyable
  from a Settings → Diagnostics screen. Anything that fails or is slow writes to it. Never log user
  content; ids are fine.
- **An HTTP client wrapper** that times out any request with no answer (30 s here) and logs failures,
  error statuses and slow successes.
- **Optional upload** of warn/error entries to the backend, behind a user switch and a server-side
  kill switch, never blocking or throwing into the caller.
- **Numbered startup markers.** If `main()` awaits several inits before the first frame, print
  `[main] 1/4 …` before each. The last line printed is the step that hung. A step that throws shows
  an error screen with Copy details instead of leaving the launch image up.
- **Collected errors need someone told.** Alert on them, or they aren't monitoring.

## Pulling the log without the tester

If the log lives in UserDefaults, you can read it off a cabled phone; see
[pull-files-and-logs.md](pull-files-and-logs.md). Extract only that key.
