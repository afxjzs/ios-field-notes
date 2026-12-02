# Vision OCR: configuration and what it gets wrong

`VNRecognizeTextRequest`, iOS 26, real receipt photos, 2026-06.

## Configuration that worked

- `recognitionLevel = .accurate`, `usesLanguageCorrection = true`
- `automaticallyDetectsLanguage = false` and `recognitionLanguages = ["en-US"]`
- Run `handler.perform([request])` off the main thread (`DispatchQueue.global(qos: .userInitiated)`).

## Accuracy isn't the bottleneck; confidence is useless

Across real photos, including one rotated 90°, crumpled, on a textured background, Vision read the
text at about 1.0 confidence. No cloud OCR was needed. Because confidence is always about 1.0, it's
worthless for deciding what to review. Triage on **where a result came from** (exact code match vs a
model guess) instead.

Expect glyph confusion even at 1.0: `O`/`0`, `I`/`1`, `S`/`5`, occasional Cyrillic lookalikes.
"SALE TRANSACTION" came back "SALE INANSACTION," "Balance" as "8alance." Junk filters keyed on exact
words miss these; anchor on a distinctive fragment and allow substitutions, narrowly.

## It doesn't give you rows

- **Prices split:** dollars and cents come back as separate observations (`$4` / `99`).
- **Columns interleave** on multi-column receipts, and reading order doesn't pair names with prices.

## Normalize orientation before trusting geometry

`VNImageRequestHandler(cgImage:options:)` was called with **no `orientation:`**. Photos that display
upright only because of their EXIF orientation flag were read as raw rotated pixels: every box came
back tall and narrow. Text-only logic didn't care. Once a geometry-based filter was added, rotated
photos returned **zero** items on device while the same OCR gave about ten in tests.

Fix: pass `CGImagePropertyOrientation(uiImage.imageOrientation)` to the handler. Then a sanity check
for any trace: a product name's box is **wide and short**. Tall and narrow means rotated.

## Coordinates

Vision's boxes are normalized with a **bottom-left origin**. Flip once, at the native boundary, so
the rest of the app works top-down: `let topLeftY = 1.0 - bb.origin.y - bb.size.height`.

## Geometry that generalized

Per-store junk patterns tuned on one store failed on the next. What generalized: **a real item is a
name-column line with a price at its row**, with the price column found by clustering bare-price x
positions, not hard-coded. Validated at 99% item recall and 95% junk precision across 8 stores.

Then curved and angled photos: the right-edge price column warps away from the names, and the price
rule dropped about 70% of items. Keying on the **code column**, which sits near the names and stays
aligned, fixed it. On real photos, the column nearest the text is more reliable than the one at the
paper's edge.

Use geometry as a keep-gate with a **never-empty floor**: if it keeps nothing while prices were
detected, fall back to the pattern-only result. Junk that's present beats empty and unrecoverable.

## Codes on receipts are mostly not UPCs

Most item codes on grocery receipts were store-internal SKUs (9–11 digits) or 12–13-digit values
failing the UPC checksum (often one mis-read digit). A barcode-database lookup by receipt code found
almost nothing. Keep the checksum filter: a one-digit-off "UPC" fetches the wrong product. Log *why*
each code was skipped before concluding the lookup doesn't work.
