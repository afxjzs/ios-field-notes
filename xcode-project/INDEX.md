# Xcode project configuration

**Read this topic if** you're adding a target, setting Info.plist keys, editing `project.pbxproj`,
bundling a font, or a build fails in a way that looks like a project problem. **Skip it if** you
haven't touched project settings and the build is fine. Watch targets are in
[../apple-watch/](../apple-watch/INDEX.md).

| If you see / need | Read |
|---|---|
| Background audio/work stops on lock; nothing in the build log | [infoplist-allowlist.md](infoplist-allowlist.md) |
| An `INFOPLIST_KEY_*` setting resolves but the key isn't in the built app | [infoplist-allowlist.md](infoplist-allowlist.md) |
| `UIFont(name:)` returns nil for a bundled font | [custom-fonts.md](custom-fonts.md) |
| About to run a "New Target" wizard | [pbxproj-editing.md](pbxproj-editing.md) |
| `cannot find X in scope` in one target only | [pbxproj-editing.md](pbxproj-editing.md) |
| Adding files to a hand-written project file | [pbxproj-editing.md](pbxproj-editing.md) |
| Editor says "Cannot find type X in scope" / "No such module 'Testing'" but the build works | [compiler-and-editor-traps.md](compiler-and-editor-traps.md) |
| Release build fails with a type-checker timeout | [compiler-and-editor-traps.md](compiler-and-editor-traps.md) |
| `**bold**` shows literal asterisks in `Text`; `Optional(5)` in a string | [compiler-and-editor-traps.md](compiler-and-editor-traps.md) |
| `watchOS must be installed in order to test the scheme` | [build-commands.md](build-commands.md) |
| Build one target without the scheme; `-derivedDataPath` rejected | [build-commands.md](build-commands.md) |
| "Simulator device support disabled" after an Xcode update | [build-commands.md](build-commands.md) |
