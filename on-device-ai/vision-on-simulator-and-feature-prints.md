# Vision ML on the simulator, and storing feature prints

iPhone 17 Pro simulator, iOS 26.5, Xcode 26, 2026-06.

## The simulator can't run Vision ML requests

`RecognizeAnimalsRequest`, `GenerateImageFeaturePrintRequest` and subject lifting failed on the
simulator with "Could not create inference context" / "Failed to create espresso context." It's an
environment limit, not a bug. Comparing two existing feature prints did work.

Prove Vision-dependent logic two ways:

1. On the simulator, prove the non-blocking paths: when Vision fails, the save still happens.
2. Prove real classification on a device, or by running the same Vision code in a macOS context
   (a command-line target or test on the Mac uses the real backend).

Batch the device checks (species detection, feature prints, subject lift, camera) into one device
pass.

## Store feature prints with the legacy class

To keep a feature print on a SwiftData model as archived `Data`, use the legacy
**`VNFeaturePrintObservation`** (an `NSSecureCoding` class with `computeDistance(_:to:)`), archived
with `NSKeyedArchiver(requiringSecureCoding: true)`. The newer value type
`Vision.FeaturePrintObservation` (iOS 26) is `Codable` but **not** `NSSecureCoding`. Pick one and use
it everywhere: prints stored one way won't compare with prints made the other way.

## Matching is "might be"

Feature-print distance is similarity, not identity: two similar tabby cats near-match. What worked
was filtering by cheap reliable signals (species, color, distance from where it was seen), ranking by
visual distance, taking the best photo per subject, and wording every result as a possible match.
Only show a reason like "looks similar" when the measured distance supports it. Cropping to the
subject before fingerprinting (so the background stops counting) was planned as the next accuracy
step.

## Screenshots of SwiftUI without the simulator's ML

`ImageRenderer` can't rasterize `Form`, `List` or `ScrollView`. Render-only mirrors of a screen are
faithful only if kept in sync with the real view.
