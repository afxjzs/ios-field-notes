# Project docs that agents actually use

2026-06 to 2026-11.

## Files that earned their place

- **`LEARNINGS.md`**: measured facts, each dated, with versions. What was measured vs inferred.
- **`MISTAKES.md`**: how investigations went wrong. This generalized better than the findings did.
- **`INSTALLS.md`**: every build put on hardware, with date, commit, branch, and what was verified.
  Also the **one** place current hardware and OS versions are written. Five files once went stale at
  the same time because each kept its own copy.
- **`DECISIONS.md`**: why a choice was made, newest first, for anything hard to reverse or surprising.
- **`CONTEXT.md`**: the project's terms, so code and conversation use the same words.
- **`scripts/`**: sideload and relaunch helpers, committed, not in `/tmp`.

## Make every doc reachable

Four docs in one repo, 71% of its words, were linked from nothing the agent loaded automatically,
including the spec that 67 code comments cited. A doc nobody can find doesn't exist. Keep an index
in the file the agent loads at startup, with "read it when" for each entry. This repo's `INDEX.md`
files are the same idea.

## Cite symbols, not line numbers

`Matcher.startToleranceSeconds`, not `Matcher.swift:74`. Line citations went wrong within the hour,
because fixing the code they point at is what moves them.

## Don't let docs quote controls that no longer exist

A button was renamed, and the docs quoting the old name told readers to press it for eighteen days.
A test now fails when a UI string quoted in a doc is gone from the source, and names the docs that
quote it. Retired labels move to a list, and docs naming them must say where they went.

## Record dead ends with "do not re-try"

Write down experiments that failed, with enough detail that nobody repeats them: "frequent updates
flag: no effect, don't re-run." Measured values that look tunable ("the matching window is 120 s;
widening it was measured and broke matching") need the measurement next to them.
