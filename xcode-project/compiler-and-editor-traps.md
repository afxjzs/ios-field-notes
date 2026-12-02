# Compiler and editor traps that look like project problems

Swift 6, Xcode 26 and 27, 2026.

## SourceKit false positives

After an agent writes a file, the editor often shows "Cannot find type X in scope" for types in other
files, "No such module 'Testing'" or "'UIKit'", `@Model` macro init mismatches, or "'main'
attribute" errors. SourceKit analyzes one file at a time and can't see the rest of the module.
**Trust `xcodebuild`, not the editor diagnostics.** A flood of them during a refactor is normal.

## Type-checker timeouts fail Release builds

Long `+` chains of interpolated strings and stacked ternaries in a SwiftUI view body made the Release
build fail with a type-checker timeout, three times in one project. Pull the expression into a local
`let` or a small function.

## Markdown in a concatenated `Text`

`Text("a **b** c" + "d")` takes the non-localized overload and renders the asterisks literally. Only
string literals get markdown.

## Optionals in string interpolation

A now-optional `Int` inside `"\(…)"` prints `Optional(5)`, with only a warning. An incremental build
shows warnings only for the files it recompiled. When you change a type to optional, grep the
interpolations.

## `Task { }` is not a sequential statement

A cleanup `Task` started before creating a Live Activity ran after it and ended the new activity. Put
dependent steps in one task, in order.

## Objective-C exceptions skip Swift `catch`

Some frameworks report misuse by throwing an Objective-C exception. Swift's `catch` can't see it, and
the app aborts. HealthKit does this; see
[../healthkit/authorization.md](../healthkit/authorization.md). Run new framework calls once (the
simulator is enough for HealthKit) before installing anywhere.
