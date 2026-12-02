# Getting evidence from a watch your tools can't reach

watchOS 10.6, 2026-09 to 2026-10.

If `devicectl` can't reach the watch, forward its evidence to a device it can reach:

1. The watch app writes its own event log **to storage**, not memory. An in-memory breadcrumb dies
   with the process, and watchOS closes apps on its own schedule.
2. It forwards each line to the iPhone app with `WCSession.transferUserInfo`, which the system queues
   and delivers even if the sender is later killed.
3. The iPhone app appends the lines to a file in its container. Pull it with
   `devicectl device copy from`
   ([../device-testing/pull-files-and-logs.md](../device-testing/pull-files-and-logs.md)).
4. **Record the first step of every path before any `await`**, so a stall still leaves a mark.

## Things learned using it

- `transferUserInfo` delivery time varies widely: one forwarded error arrived in about a second,
  another in **35 seconds**, after the phone's 15-second launch timeout had already fired with no
  reason. An empty file right after a test isn't evidence yet. Make your timeout message name the
  likely cause itself.
- Early instrumentation logged only once a session was running, so "the launch never arrived" and
  "it arrived and stalled" looked the same. Two slow watch installs were spent on measurements that
  couldn't tell them apart. Instrument the very first step.
- A person cleared the watch's on-screen log before it was read, on the first launch that ever
  worked. Forward every line as it's recorded, so the watch never holds the only copy.
- Log a repeated failure once and count it. One line per refused GPS batch was 95% of a whole run's
  log.

The phone's system log (`healthd`, `appconduitd`) covers what the watch app can't see about itself.
