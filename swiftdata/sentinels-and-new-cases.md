# Sentinel values, stored flags, and adding a new kind

Swift 6, 2026-09 to 2026-10. Not SwiftData-specific, but it's where it hurt.

## An exhaustive `switch` protects only the code that switches

A model gained a `shape` enum so a new kind of record couldn't silently break anything. It caught every
reader written as a `switch`, and none of the five that derived the same answer from stored fields:
a "damaged data" check that reported every healthy new record as destroyed, a summary that showed
"Rounds 0," an export that wrote a value byte-identical to the damaged-data signature, an edit link
that sent the new kind to the wrong editor. Nothing was ill-typed, so the compiler couldn't help.

Before adding a case, grep every existing derivation of what the case changes, by **field name**.
Plain `Int` fields have no compiler link to the new type; only a text search finds their readers.
It took about a minute.

## Stored sentinel zeros keep producing readers

New-kind records stored `0` in the old fields to mean "described elsewhere." Converting readers one
by one never ended; four more said something false after the first five. What ended it was changing
the fields to `Int?` holding nil. The compiler then listed every reader that relied on the zero, which
grep can't do. A launch-time repair cleared zeros already stored.

The compiler missed two: a validator that looped over derived values (with nothing to loop over, it
refused nothing), and `Optional(5)` in string interpolation. And a 0 isn't always a sentinel: a
continuous run really does walk for 0 seconds.

## `nil` must mean one thing

A descriptor column written only for complex records would make `nil` mean both "simple" and "recorded
before this column existed," and old rows would be blanked in the export. Write it for every new
record, so `nil` means only "old."

## A stored flag standing in for a question

Two silent bugs, same shape: a boolean "has a log been written?" that nothing ever set to true, and a
"pending count" that counted only one of two record types after the question had widened. Neither
could error or fail a test; both made a screen confidently wrong.

The tell: a stored boolean or count that duplicates something the store already knows. Ask the store,
at a moment that happens once rather than on every render.

## A data-model change stops where readers stop

Moving to a new source of truth (a list of blocks) was right and was done for the model, while eight
places in validation, display, duplication and export still read the old flat fields. Validation and
display are the layers a person judges the app by. Grep the old field names before calling a model
change done.
