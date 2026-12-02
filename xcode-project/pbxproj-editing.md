# Editing `project.pbxproj`, and target wizards

Measured on Xcode 26 and 27, 2026-07 to 2026-10.

## Commit before any wizard

Xcode's "New Target" wizard rewrites the whole `project.pbxproj` and doesn't say what it touched. In
one run it added the target, **downgraded `objectVersion` from 77 to 70**, re-emitted unrelated
settings with different quoting, and moved an existing group into a synthetic
`Recovered References` group. None of that was necessarily harmful; none of it is reviewable without
a diff. Commit first. Afterwards, `git diff --stat`, then read the **deletions** first.

## Re-parent; don't author

When a wizard puts a correct object on the wrong target, move the reference. Moving existing UUIDs
between targets' `buildPhases` and `dependencies` arrays can't create a dangling UUID. Writing new
entries can. Delete whole targets in the Xcode UI, which cleans up cross-references.

## Practical notes

- Indentation is **tabs**. Check exact whitespace before an exact-match edit:
  `sed -n '<n>p' <file> | cat -et` (macOS `cat` has no `-A`).
- Settings appear **twice per target** (Debug and Release). Change both.
- A `Recovered References` group after a wizard is usually cosmetic. Check whether the group is still
  bound through `fileSystemSynchronizedGroups` before worrying.

## Synchronized groups vs plain groups

- **`PBXFileSystemSynchronizedRootGroup`** (`objectVersion` 70+) picks up new files from disk. Don't
  edit the project file to add sources there.
- **A plain `PBXGroup` doesn't.** A new file there needs: a `PBXFileReference`; **one `PBXBuildFile`
  per target** (own id, same `fileRef`); the file ref in the group's `children`; and each build file
  id in that target's `PBXSourcesBuildPhase`. Miss one target and you get `cannot find X in scope` in
  that target only. A `Shared/` folder used by an app and its widget or watch app is where this bites.

## Agents editing a hand-written project file

Watch for **object-id collisions**: agents have given two objects the same id. Have the agent pick
fresh ids and build after every change. If the project can use synchronized groups, prefer them and
stop editing the file for sources.
