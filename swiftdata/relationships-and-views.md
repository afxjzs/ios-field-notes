# Relationships and views

iOS 26, Swift 6, 2026-07 to 2026-09.

## Reassigning a to-many relationship orphans the old rows

`deleteRule: .cascade` fires when the **parent** is deleted, not when a child leaves the
relationship. `parent.children = newChildren` sets the old children's inverse to nil and leaves them
in the store. If every reader goes through the relationship, the orphans appear nowhere, and each
edit silently adds dead rows. Delete the old children explicitly before assigning new ones.

## Views should render snapshots, not live `@Model` objects

Deleting the record being viewed crashed the app: SwiftUI re-rendered and read a cascade-deleted
child. Copy what the view needs into value types when it appears and never touch the `@Model`
objects again. That also made "parse again and replace in place" and "re-adding the same item
replaces it" safe.

Related: make destructive actions unavailable while an async replace is in flight. A delete during a
re-parse resurrected the record when the replace landed.

## Staging records that join later

A pattern that worked for data captured before the thing it belongs to exists (notes during a
workout, before HealthKit has the workout): save immediately with a null foreign key, keyed by your
own session id, and run a reconciliation sweep on every refresh and before export. Two lessons:

- Reconcile on the **session**, asking "does anything here still need joining?", not on one record
  type. A sweep written for one type left the other waiting forever.
- A snapshot taken before reconciliation runs looks exactly like a matching bug. Check whether the
  state is merely young before concluding it's wrong.
