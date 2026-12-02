# Flutter framework traps

Flutter versions from mid-2026 through 3.50, 2026-06 to 2026-11.

## A same-named top-level function shadowed `setState`

A toggle snapped back to off; other "set a field, update the UI" actions felt stale. `onChanged` fired
and set the field, but `build()` never ran again.

The project had two `safeSetState`s: an extension on `State` that calls `setState` when mounted, and a
leftover **top-level function** that ran the closure and never called `setState`. An unqualified call
inside a `State` resolves to the top-level function before the extension member, so every call bound
to the no-op. Deleting the stub fixed reactivity app-wide.

If a handler clearly fires and the UI doesn't update, log in `build()` to confirm a rebuild, then check
that the `setState` helper is the real one. Converted or generated code is where these hide.

## SnackBar with an action: it stays up, and its button can die

After Flutter 3.50, an UNDO snackbar never went away and its button did nothing. Four defects stacked:

1. **Flutter 3.50 changed the default:** a `SnackBar` with an `action` has `persist: true` and ignores
   `duration`. Pass `persist: false` for a notice that should time out. Check every action snackbar
   after upgrading.
2. **A dead `BuildContext` in a deferred callback.** UNDO's handler called `ScaffoldMessenger.of(context)`
   with the list's context. Swiping the last item removed the list, so the context was gone when UNDO
   was tapped, and the lookup threw a null check.
3. `SnackBarAction` closes the snackbar only after its callback returns, and works once. The throw left
   it on screen with a dead button.
4. UNDO tapped while the original write was still in flight was silently dropped by an in-flight
   guard. Wait for the write instead.

In any callback that runs later (a snackbar action, `Future.then`, a timer), capture what you need
(`ScaffoldMessenger.of(context)`, theme values, handlers) up front, before the action that may remove
the widget.

## Build output committed to git

GitHub rejected a first push: a 121 MB `Flutter.framework.dSYM` under `build/`. There was no
`.gitignore`, so `build/` and `.dart_tool/` had been committed. Adding a `.gitignore` and
`git rm -r --cached` stops future commits but doesn't help: the blobs are still in history, which the
push check scans.

```bash
git filter-repo --path build --path .dart_tool --invert-paths --force
git remote add origin <url>     # filter-repo removes origin as a safety measure
```

`.git` went from 237 MB to 9.2 MB. Rewrite history only if nobody else has pulled it.

## Widgets that ignore synthetic taps

`idb` taps drive buttons, nav and text fields. `Dismissible` swipes work with a deliberate full-width
drag (`idb ui swipe X1 Y X2 Y --duration 0.3`); long-press works with `tap --duration 1.2`. `Switch`
taps are unreliable, and a `SnackBarAction` isn't in the accessibility tree at all. Verify those
through tests or a person.
