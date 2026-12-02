# Measure before theorizing

From two days spent on "workouts won't reach the watch" (2026-08) and later watch work (2026-09 to
2026-10). Almost none of that time went to the actual cause.

## The recurring shape

Most mistakes were one failure in different forms: **preferring a plausible explanation to a cheap
measurement.** The measurements that moved things forward were all trivial and all available on day
one:

- `devicectl device info lockState` against the phone and the watch, minutes apart: one works, one
  times out.
- Pinging the watch.
- Sending two never-before-seen items instead of arguing about whether one was already there.
- Adding the same item by both routes and seeing which arrived.
- Showing "overdue by 1d" next to a queue entry, which turned "2 queued" into "2 queued, both dead."

## Habits

- **Read the project's own docs first**, before generating hypotheses. A feasibility doc in the repo
  already held the answer, and wasn't read until day two. Read the **whole** file: `head -80` on a
  playbook cut off the section that was needed. Open every doc that touches the subsystem; a doc
  titled for Xcode targets held the paired-watch answers.
- **A UI string is not a measurement.** It's a claim someone wrote. One screen carried three separate
  false claims about watch state, all reading phone-side data, and one was repeated to the user as
  fact.
- **Label inferences as inferences.** "Nothing has ever reached the wrist" was inferred from a flag
  that tracks *completion*, not delivery. A neat theory built on matching arithmetic was wrong. Each
  cost the user a trip to check something that was never going to be true.
- **Establish that a subsystem is involved before proposing changes to it.** Changing the home Wi-Fi
  was proposed before showing Wi-Fi mattered. It would have hurt every other device, and it didn't
  matter: the watch talks to the phone over Bluetooth.
- **Spend an install on the instrument before the fix.** A fix for a suspected permission stall was
  built and installed; better logging on the next build showed the app wasn't being launched at all.
- **Check whether the state is young before calling it wrong.** A snapshot taken before a
  reconciliation ran looked exactly like a matching bug, and an outside review specified a whole
  redesign for a failure that hadn't happened.
- **When a failure follows a success, read the success too.** The cause of one failed launch was in
  the run before it, which logged every start step **twice**. Nobody read it because it succeeded and
  no line said `ERROR`. Look for duplicates as well as errors.
- **An absence is evidence only next to a presence.** "Nothing in the log" meant something only once
  a clean run showed the line that should be there.
- **A noisy log can still hold the real failure.** "This log is usually noisy" isn't a reason to stop
  reading it.
- **Clear a jammed queue before testing on top of it.** A whole day of delivery tests ran behind a
  26-hour-old stuck item.
- **A workaround isn't a fix.** Calling a thread closed because a workaround existed moved attention
  off a live problem the user still had.
