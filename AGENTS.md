# For AI agents

This repo is a set of measured notes about building iOS apps with an agent in the loop. Use it as
reference, on demand.

## How to read it

1. Open [INDEX.md](INDEX.md). It lists topics with "read it if" and "skip it if."
2. Open the `INDEX.md` of each topic that matches the project **and** the problem in front of you.
   Each topic index maps symptoms to files.
3. Open only the files whose symptom matches. Each file stands alone.
4. Read [agent-habits/INDEX.md](agent-habits/INDEX.md) once per session before you diagnose anything.
   Most of the time lost in these projects went to plausible explanations tested late, not to hard
   problems.

**Read a file you open all the way through.** The answer has been past line 80 before, and truncating
the read cost a day. These files are short so that reading them whole is cheap.

**A topic's "read it if" is a hint, not a gate.** If you're stuck on a subsystem, open every topic
that touches it. The paired-watch answers once sat in a file whose title was about Xcode targets.

## How to treat what you read

- These are one developer's notes, measured on specific hardware and OS versions, named in each
  file. They are evidence, not guarantees. If the user's versions differ, say so, and re-measure
  anything you build on.
- Keep "this file says" separate from "I checked." Tell the user which one you're reporting.
- Never copy identifiers out of examples. Placeholders like `<UDID>` must be discovered for the
  project in front of you.

## Contributing back

If you find something new, write it the same way: one file per finding, symptom first, versions and
date, what was measured and what was inferred, then a one-line entry in the topic's `INDEX.md`.
