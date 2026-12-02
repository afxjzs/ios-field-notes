# "Could not be established": ping the watch first

Series 5, watchOS 10.6, 2026-08 to 2026-09.

## Symptom

Xcode, `devicectl` and the Devices window all say "a connection to this device could not be
established," for every kind of unreachability. `devicectl list devices` still shows the watch as
`available (paired)`, while every command times out:

```
ERROR: A connection to this device could not be established.
       (com.apple.dt.CoreDeviceError error 4000)  ... Operation timed out
```

## First move: ping it

Get the watch's IP from your router (the watch's own Wi-Fi screen doesn't show it), then:

```bash
ping -c 10 <watch-ip>        # one-off
ping -i 2 -c 90 <watch-ip>   # 3-minute trace; failures are usually intermittent
```

| Ping result | Meaning |
|---|---|
| 1–5 ms, 0% loss | Network fine. Look at Developer Mode, provisioning or trust. |
| Replies, hundreds of ms, heavy loss | Reachable, **not usable**. Device preparation moves disk images for minutes and will time out. |
| `Host is down` / `No route to host` | Off the network, whatever its Settings screen says. |

Real numbers from one ten-minute window: 25% loss at 570 ms average, then 100% loss, then 90 packets
with zero replies. Same watch, same network, no changes.

## Why

A watch prefers the Bluetooth link to its iPhone and uses Wi-Fi only when the phone is unreachable,
and it powers the radio down between beacons with the screen off. To hold it on Wi-Fi: **turn
Bluetooth off on the paired iPhone**, wear the watch so it stays unlocked, set Settings → Display &
Brightness → Wake Duration → 70 Seconds, stay near the router. Series 5 and older are **2.4 GHz
only**.

## You may not need the Mac to reach it at all

Install, launch and logs can all go through the phone
([install-failures.md](install-failures.md), [remote-diagnostics.md](remote-diagnostics.md)).
A `devicectl` timeout against the watch is a failed measurement, not a failed install. Verify
installs in the iPhone's Watch app or on the wrist.

## The lesson

"Could not be established" is a claim about reachability, and ping is the cheapest test of exactly
that claim. Plausible causes (a missing icon, VPN interference, the wrong subnet) cost hours while the
one-command measurement sat untried.
