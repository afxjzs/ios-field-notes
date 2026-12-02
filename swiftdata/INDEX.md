# SwiftData

**Read this topic if** you're changing a SwiftData model, a relationship, a stored default, or
writing a migration test. **Skip it if** there's no SwiftData or no model change.

Measured on iOS 26/27, Swift 6, 2026-07 to 2026-10.

| If you see / need | Read |
|---|---|
| Installing an older build silently destroyed data | [schema-and-migrations.md](schema-and-migrations.md) |
| A migration test passes but proves nothing; `Schema` contains a type you didn't list | [schema-and-migrations.md](schema-and-migrations.md) |
| Replacing a to-many relationship leaves dead rows | [relationships-and-views.md](relationships-and-views.md) |
| Deleting the record on screen crashes the view | [relationships-and-views.md](relationships-and-views.md) |
| Adding a new kind/case to a model; zeros or flags that mean "not set" | [sentinels-and-new-cases.md](sentinels-and-new-cases.md) |
