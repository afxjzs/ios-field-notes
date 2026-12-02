# Keeping personal details out of a public repo

From taking an app's repo public, 2026-09 to 2026-10.

## The rule

**Committed files carry the lesson; git-ignored local files carry the specifics.** A doc says "heart
rate per leg separated running from walking"; the numbers stay in a private notes file.

- **Never commit:** device ids or names, the Apple Team ID, personal dates and times, health data,
  export filenames with real dates, testers' names or emails, API key ids tied to an account.
- **Commit messages too.** The original repo could never be published because personal details were
  in its commit messages, where no later edit reaches. It was replaced by a fresh repo.
- **Where specifics live:** a local xcconfig for the Team ID (`Config/Local.xcconfig`, with a
  committed template), a local env file for device ids (`scripts/local.env` + `local.env.example`),
  and a git-ignored `private/` folder for notes.
- **Commands in docs use placeholders** (`<PHONE_UDID>`), and the scripts read the local file.

## A commit guard

A pre-commit and commit-msg hook blocks any added line or message containing a value from a
git-ignored list. It **refuses to run** (blocking the commit) if the list is missing or empty: a guard
with nothing to look for passes everything and looks exactly like one that found nothing. Template in
[../templates/](../templates/INDEX.md).

It catches listed values only. Prose about someone's health or life has no fixed string to match.

## Examples come from nowhere

A "realistic" example value was copied from a row of real personal data. It went into test fixtures,
a doc comment, a README shipped with every export, and a commit message, and was pushed. The guard
passed it because the value wasn't on its list. Use round, obviously invented values (`600/120`), and
never values read from real data, exports or device logs.

## Before the first public push

Search the whole tree **and** `git log -p` for: emails, names, UDIDs (`[0-9A-F]{8}-`), Team ID, key
ids, home-directory paths, private URLs, bundle ids that reveal a personal domain, and real data in
fixtures.
