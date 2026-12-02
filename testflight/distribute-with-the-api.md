# Assigning builds to tester groups with the App Store Connect API

2026-07 to 2026-08. JWT auth with the same API key used for uploads (PyJWT works).

## Know which group your testers are in

- **Internal** group with "access to all builds": testers get every valid build at once, no review.
- **External** groups need **Beta App Review** for each new version; testers install only after Apple
  approves (hours to about a day). A public link belongs to an external group.

In our case the real testers were internal and one external group was empty. A build was routed to
the empty external group and submitted for review, which accomplished nothing. Check membership first:
`GET /v1/betaGroups/{id}/betaTesters`.

## The flow

1. Find the build: `GET /v1/builds?filter[app]=<appId>&sort=-version`. Use the top-level endpoint; the
   app-scoped `/v1/apps/{id}/builds` rejects `sort` and `filter[version]`. Wait for
   `processingState: VALID`.
2. Assign it to **each** group:
   `POST /v1/betaGroups/{groupId}/relationships/builds` with
   `{"data":[{"type":"builds","id":"<build>"}]}` → 204.
3. What to Test: `PATCH /v1/betaBuildLocalizations/{locId}` (id from
   `GET /v1/builds/{build}/betaBuildLocalizations`), attribute `whatsNew`. Build JSON in a script;
   shell quoting mangles embedded quotes.
4. External review: `POST /v1/betaAppReviewSubmissions` with the build relationship → 201,
   `WAITING_FOR_REVIEW`.

## Verify from the group's side

`GET /v1/builds/{build}/relationships/betaGroups` returned `[]` for a correctly assigned build.
`GET /v1/betaGroups/{id}/relationships/builds` showed the truth.

## Script it, and print what each group sees

Public-link testers once sat about 45 days on an old build because a new one was assigned to only one
of two external groups. A small script that assigns to every group and then prints **the newest build
each group sees** makes a missed group obvious. Run it after every upload.

`usesNonExemptEncryption: false` on the build (set in Info.plist) avoids the export-compliance prompt.
