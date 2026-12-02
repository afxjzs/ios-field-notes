# Uploading with `altool` and an API key

2026-06.

```bash
xcrun altool --upload-app --type ios -f "build/ios/ipa/<App>.ipa" \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID> --apple-id <numeric app id>
```

- The issuer id and key id are identifiers, not secrets. The secret is the `.p8` file.
- **`altool` looks for `AuthKey_<KEY_ID>.p8` in `~/.appstoreconnect/private_keys/`** (among a few
  fixed folders), not wherever you keep keys. Copy it there before uploading. Never commit it.
- `--apple-id <numeric app id>` skips the bundle-id lookup.

## Error 19 is usually an expired agreement

`Cannot determine the Apple ID from Bundle ID (19)` or
`403 FORBIDDEN.REQUIRED_AGREEMENTS_MISSING_OR_EXPIRED` isn't a key or network problem. A required
Apple agreement has expired or is waiting to be accepted. The (19) error is the same lockout in
disguise: every key fails identically. Only the account holder can fix it: App Store Connect →
Business (Agreements, Tax, and Banking) → accept. Then re-run the same upload; no rebuild.
