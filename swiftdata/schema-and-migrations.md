# Schema changes, downgrades, and migration tests

iOS 26, Swift 6, 2026-09.

## Installing an older build destroys data silently

A store holding rows of a new model type, opened by an older build whose schema lacks that type:

- **It opens.** No error. Core Data logs only
  `Persistent History (1) has to be truncated due to the following entities being removed: (<Entity>)`
  and drops the table.
- Reopening with the current schema doesn't bring it back. The parent records now look like valid
  records with nothing in them.

Sideloading installs over the same bundle id and keeps the container, so checking out an old commit
and running it once is enough. **There's no undo.**

What helped: a warning in the sideload script naming the commit before which installs are destructive,
an install log of commits, an export that includes the child rows, and code that recognizes the
damaged state and says so instead of showing it as real.

"Nothing reads this field any more" is true only inside the build that stopped reading it. A
downgrade is a reader you didn't consider, and on iOS it's one command away.

## `Schema([...])` includes types you didn't list

`Schema` pulls in the destination of every relationship a listed model declares. A model with
`@Relationship(inverse: \Child.parent)` brings `Child` in even when you leave it out of the list.

That silently broke a migration test: its "old" schema was the current list minus `Child`, which was
byte-identical to the new schema. It wrote and read the same schema, passed, measured nothing, and was
then quoted as evidence that real data would migrate safely.

- **Assert the premise.** Check that the old schema really lacks the entity before proving anything
  with it. One line turned an invisible failure into a visible one.
- Declare previous shapes in a `VersionedSchema`, not by omission. Nested types keep their entity
  names.

## Before launch, wiping is fine

One pre-launch app simply deleted and recreated the store on any schema change, which avoided
migration work while the model was still moving. Don't carry that past the first real user.
