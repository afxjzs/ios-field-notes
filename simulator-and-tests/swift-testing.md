# Swift Testing traps

Xcode 26.6, 2026-07-29.

## One trap crashes the whole suite

Swift Testing runs the suite in one process. A trap anywhere (for example, indexing an array past its
end inside an assertion) marks **every** test "crashed with signal trap." When everything fails at
once, look for the crash report in `~/Library/Logs/DiagnosticReports/<App>-*.ips`, not for dozens of
real failures.

Write tests trap-safe: assert the count before checking elements, use `try #require(array.first)`
rather than `array[0]`.

## Assert the premise

A test whose setup must be a certain way should check that it is. A migration test whose "old" schema
was accidentally identical to the new one passed while measuring nothing
([../swiftdata/schema-and-migrations.md](../swiftdata/schema-and-migrations.md)).

## A passing suite says nothing about unreached code

A build was reported as "361 tests pass" while a new HealthKit call crashed both apps at launch: no
test called it. Say what exercised the new lines, not how many tests passed. The simulator has real
HealthKit, so a short test calling the new code would have caught it.
