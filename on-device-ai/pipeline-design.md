# Designing an OCR + LLM pipeline

From a shipped receipt-scanning feature (iOS 26, 2026-06 to 2026-07). The ideas apply to any
"camera → text → structured records" feature.

## Split fast and slow

1. **Fast:** run OCR, scrub sensitive lines, and pull out one value you can find by plain string
   matching (here, the store name from the header).
2. **Slow, in the background:** the LLM step.

Ask the person to confirm the fast value while the slow step runs. The confirmed value also feeds the
LLM as context.

## Deterministic safety nets around the model

The model is the first pass, not the authority. Every place it was unreliable got a small, tested,
conservative function after it: junk-line filters (totals, tax, deposits), store detection by string
match, a guard against the store name leaking into a field, the prompt-example denylist, overlap-ranked
"you already have this" suggestions, and deduplication of the same item surfaced twice.

"Conservative" means bias toward keeping a questionable row (a person can discard it) over dropping a
real one (silent data loss).

**Never silently default a guess.** An early bug set every row's store to the wrong one. If detection
isn't confident, preselect nothing and make the person choose.

## A person reviewing is the correctness guarantee

The model drops and misnames things, so review is the mechanism, not polish: show the raw source next
to each result, make every field editable, surface fuzzy matches for one-tap confirmation, and bucket
rows by trust (confident ones checked, guesses unchecked).

Tune fuzziness to who pays for a wrong guess. A suggestion the person confirms can be loose
("English Cucumbers" → "Cucumber"); a silent automatic link must stay exact. Naive plural stripping
broke common produce ("apples" → "appl"); strip a plain trailing "s" and keep a small irregular list.

## Privacy

On-device OCR means the image never has to leave the phone. Scrub sensitive lines (card numbers,
loyalty ids, cashier names) **before** any text is stored, shown, or sent to a model. Drop whole
lines, err toward keeping product lines, and comment each pattern so the rules are reviewable. If a
cloud step is ever added, it gets already-scrubbed text, never the image.

## Testability

You can't unit-test the model, the camera, or real OCR quality. Put each behind a narrow interface
with a passthrough default, keep the pipeline free of UI context, and test everything deterministic
around them (about 170 tests in that feature). A green build means the plumbing works, not that the
feature is good. That feature took **six** on-device passes to harden, and nearly every real bug was
found only on the device.

## Ship it behind a flag, labeled beta

Give the risky feature its own flag, label it BETA with its known limits tracked, and capture data you
don't trust yet without showing it. Release becomes a flag flip plus a device pass.

## Learning from corrections

If scanning more should make results better, wire both halves: **write** a learned mapping when the
person confirms or corrects, and **read** it deterministically **before** the model on the next scan.
An audit found the first version wrote mappings the model step never read.

- Best-effort writes hid a half-deployed feature: with the server function missing, every lookup
  silently fell back and the feature looked inert. Validate the whole path on the real backend before
  a device test.
- A person's explicit correction is never best-effort. Fail loudly if it doesn't save, and learn the
  corrected value, not the item it was matched to.
- "Highest confidence wins, ties keep the incumbent" stops a person from fixing their own earlier
  mistake. Let a group's latest confirmation override its own earlier one.
- A threshold like "trust a mapping once two households agree" hides the feature from the first user.
  Make it a config value, set to 1 until there's scale.
