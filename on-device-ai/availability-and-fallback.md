# Availability gating and fallback

iOS 26, Xcode 26.6, 2026-06 to 2026-08.

## Gate twice, then check availability

Foundation Models needs iOS 26 and an Apple Intelligence device, and even then the model may be
downloading or turned off.

```swift
#if canImport(FoundationModels)
import FoundationModels
#endif

if #available(iOS 26, *) {
    guard case .available = SystemLanguageModel.default.availability else { /* fallback */ }
}
```

Device not capable, model not downloaded, and user turned it off all come through that one check.

## The model must never block a flow

- A native plugin or service replies "not available" as a **normal result**. It never fails the call
  over unavailability or a model error.
- Model the degraded result as a first-class value (a passthrough of the raw text, or a plain list
  view with a visible one-line reason). "Never throws, never returns empty."
- Degrade to a deterministic floor, not to nothing: a regex that finds trailing prices, a heuristic
  that's coarse but usable. The model is an upgrade on the floor.
- Save the user's data even when structuring fails; record why.
- **Test with Apple Intelligence turned off** on a real device, not just by reading the code.

## Guardrail refusals look like any other error

A guardrail trip, a decode failure and other model errors all land in the same `catch`. You can't
tell a content-filter refusal from a parse error at runtime without deliberate instrumentation.

## The simulator says available, then throws

On a Mac whose own Apple Intelligence wasn't usable (2026-07-30), the simulator reported
`SystemLanguageModel.default.availability == .available`, and generation then threw an XPC-bridged
`NSError` (`GenerationError -1` / `ModelManagerError 1026`). Those bridged errors **don't cast to
`LanguageModelSession.GenerationError`**; match on the `NSError` domain and code. Real model output
needs a capable device, or Apple Intelligence enabled on the Mac.

Keep debug-only sample data so the UI downstream of the model is exercisable on the simulator.
