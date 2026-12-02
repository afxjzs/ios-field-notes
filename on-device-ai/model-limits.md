# What the on-device model won't do reliably

iOS 26, iPhone 15 Pro / 16 Pro, 2026-06 to 2026-08.

## It drops items, and it's not repeatable

Structuring a receipt into line items returned **4 products one run and 10 the next on the identical
image**, and dropped both alcohol items every time. (Content filtering is the likely cause of the
alcohol drops; that part isn't proven.) A correction loop can't recover an item the model never
emitted, and "did you miss any?" re-prompts double the latency without being reliable.

Design for an incomplete result: keep a manual add, show the raw source beside the structured result,
and never treat "the model returned N" as "there were N."

## Replace it where a deterministic signal exists

The OCR text captured every product line, every time. Extracting lines deterministically from the OCR
and demoting the model to a narrow per-line name cleanup went from 4-or-10 to 9/9 on every run. If the
input already contains the answer (text, positions, a schema), an LLM in that seat only adds variance.

The model is good at language tasks: turning "STOK CLD BRW" into a readable name, writing a short dish
title from an SEO headline. Use it there.

## It's slow and opaque

A structuring call took about 20 s, with no streaming or partial results to show. Progress UI will be
indeterminate; don't promise a percentage. Hide the wait behind useful work
([pipeline-design.md](pipeline-design.md)). One big call beats many small ones at this speed, but it
puts more weight on a single prompt.

The model is roughly 3B parameters with a ~4k-token context. Use it to structure text you give it,
not for world knowledge. A long recipe overflowed the context.

## Repair rules: bounded, never inventive

The recipe app accumulated about a dozen deterministic repairs on model output, each from a real
on-device failure: drop a step that references itself; strip a unit repeated inside the amount
("1.5 cups cups"); promote a note that's only a quantity into amount/unit; send unassigned
ingredients to the final step with a note; have the final step consume dangling outputs.

The rule that kept them honest: **repairs extend what the model declared; they never invent
structure.** One rule could fabricate a whole graph from output that declared no edges; it now stands
down and the result falls back. Cycles and forward references fall back too.

## Untrusted numbers from the model

A 20-digit "amount" passed a decimal check and trapped `Int(Double)` at render time, bricking that
saved record. Clamp model numbers to sane ranges, use `Int(exactly:)`, cap denominators, and pass
through unparseable values with a marker rather than computing a wrong number.
