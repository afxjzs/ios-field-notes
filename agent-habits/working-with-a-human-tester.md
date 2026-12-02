# Working with a person and their real devices

2026-06 to 2026-10. The agent can build, install and pull logs; it can't see the screen, tap, or
unlock the phone.

## Ask for the unlock with a dialog, at install time

- A yes/no dialog ("🚨🔓 Is your phone unlocked?") works far better than a line in chat. The dialog
  usually raises a desktop notification; chat text gets buried under build output. Make the emoji
  loud; a plain 🔓 didn't stand out enough.
- Ask **right before the install step**, not when the person agrees to install. The build takes
  minutes; the phone locks.
- Then: install → ask → on "yes," launch or run `relaunch.sh`. Don't announce and try anyway.

## Ask whether the app is in use

Installing terminates the running app. An install was once done while the user was mid-test, two
messages after they'd said so. "Is a run (or recording, or session) in progress?" is a separate
question from "is it unlocked?"; ask both.

## Ask, wait, then write it down

An explanation ("the watch updated itself") was committed while the user had already been asked
whether they'd done it. They had. A second commit corrected the first. When a question to the person
would settle it, wait for the answer, and list the simplest explanation (the person did it) beside
the clever one.

## Don't give instructions for a screen you haven't checked

Two wrong instructions in one message (Control Center is the side button on watchOS 10, and the icon
described doesn't exist) cost the person a round trip. Check the current OS's UI, or say you haven't.

## Think about what a cleanup destroys

"Remove all workouts" was nearly recommended while the only two test items were the live experiment.
A person cleared the only copy of a log before it was read. Before suggesting a reset, a clear or a
restart, say what evidence it destroys, and collect logs first.

## Use their reports well

- A person often reports several observations in a row. Each may be a separate cause; restate the
  list so nothing gets merged or dropped.
- Screen recordings are excellent evidence for motion bugs; read them frame by frame
  ([../device-testing/pull-files-and-logs.md](../device-testing/pull-files-and-logs.md)).
- Prefer a sideloaded build on their phone over TestFlight when they're the only tester.
- Run every command you can run yourself; hand over only what truly needs them (`sudo`, a physical
  button, a dashboard only they can reach).
