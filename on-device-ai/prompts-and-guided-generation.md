# Prompts and guided generation with Foundation Models

iOS 26, 2026-06 to 2026-08.

## Treat the prompt as load-bearing code

A one-line rewrite meant to fix one name collapsed the output so that nearly **every** line resolved
to one wrong value. It was reverted wholesale, and the fix moved into deterministic code downstream.

- Never merge a prompt change without a real-device pass on real inputs.
- Prefer a small, tested function after the model over another prompt sentence. It can't regress the
  other 99% of inputs.
- A prompt that reads better isn't safer. Only measured output counts.

## The model repeats your prompt's examples

Example **outputs** in a prompt leak into real output:

- A brand used as an example ("Triscuits") came back for an unrelated input. Fix: a narrow denylist of
  your own brand-like example literals, applied only when the input carries none of that literal's
  tokens. Don't denylist generic examples ("Soup"): those are outputs the model *should* produce, and
  often share no token with the input ("CHKN NOODLE" → "Soup").
- At temperature 0 it's **deterministic**: an example "Organic Cold Brew Tea" was returned for every
  scan of "CLOVER ORGANIC MLK," because "Organic" is a common word shared by both. The token-overlap
  guard couldn't catch it, because the shared word made it look justified. Choose example words that
  rarely occur in real input ("Pomegranate Lemonade").
- The model also turned junk input into examples: an address into "Almond Milk," a reference code
  into "Soup." Guard on the **input's** shape (looks like an address, phone, transaction code, mostly
  digits → pass the raw text through), not on the output.
- In a different app, the rule became **no example values in `@Guide` text at all**. Describe the
  format in words ("the number alone; the unit goes in its own field").

If prompt examples change, the denylist must change with them. Document the coupling.

## Guided generation (`@Generable`)

`session.respond(to:generating:)` with a `@Generable` struct beats asking for JSON and parsing it.

- Put per-field rules in the `@Guide(description:)`, not only in the instructions. That's where the
  model is most likely to honor a constraint.
- Use `LanguageModelSession(instructions:)` for the policy and the turn prompt for the data.
- Decode can still fail. Wrap `respond` in `do/catch`.
- **Speak the model's numbering.** A schema that wanted 0-based indexes while the prompt showed lists
  numbered from 1 produced "step 3 uses the output of step 3." Ask for numbers exactly as shown
  (1-based) and subtract in code. A stray 0 then becomes −1, an honest out-of-range error, not a
  silent clamp.
- **Make the output mirror the input 1:1 when you can.** Requiring one output ingredient per input
  line, in order, lets you keep the source text beside the parsed parts and validate against a fixed
  set of indexes. A count mismatch falls back honestly. The cost: inputs the model wants to merge or
  split fall back.
- Placeholder values ("none", "N/A", "") come back for empty fields. Normalize them to nil.
- Give layout as text when layout matters: prefix each OCR string with its rounded position
  (`[y=0.42 x=0.71] $4.99`).
- Pass side-channel context (brand, category) as separate fields, not glued into the raw string.

## Untrusted input reaches the prompt

Text from a fetched web page can steer fields like the title. The impact was content-only in that app
(no tools or links flow from model output), so it was accepted. Revisit before adding sharing or
tools.
