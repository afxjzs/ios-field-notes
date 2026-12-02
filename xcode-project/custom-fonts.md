# Custom fonts: register them in code

Measured on Xcode 26, SwiftUI, 2026-06.

## Symptom

With `GENERATE_INFOPLIST_FILE = YES` and no physical Info.plist, setting
`INFOPLIST_KEY_UIAppFonts = "MyFont-Regular.ttf"` didn't register the font. `UIAppFonts` never
appeared in the built plist and `UIFont(name:)` returned nil.

## Cause

`UIAppFonts` isn't on the generated-plist allowlist ([infoplist-allowlist.md](infoplist-allowlist.md)).

## Fix

Either put `UIAppFonts` in a partial Info.plist, or register at launch, which doesn't depend on the
plist at all:

```swift
import CoreText

static func registerFonts() {
    guard let url = Bundle.main.url(forResource: "MyFont-Regular", withExtension: "ttf") else {
        assertionFailure("font file missing from bundle"); return
    }
    var error: Unmanaged<CFError>?
    if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
        // log error?.takeRetainedValue(); don't swallow it
    }
}
```

Call it from the app's `init`. Refer to the font by its PostScript name. Leave a comment so nobody
"simplifies" it back to the build setting.
