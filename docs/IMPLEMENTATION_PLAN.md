# Implementation Plan

## Milestone 1 — Foundation (current)

- [x] Create monorepo workspace structure.
- [x] Establish product and architecture documentation.
- [x] Add initial organization, branch, membership, RBAC, module, settings and audit schema.
- [x] Add web shell and API health endpoint.
- [ ] Add production authentication/session lifecycle.
- [ ] Add authenticated organization onboarding transaction.
- [ ] Add organization/branch context and authorization middleware.
- [ ] Add tenant isolation integration tests against PostgreSQL.
- [ ] Add migrations runner, seed data and local setup verification.

Acceptance: a new owner can securely create an account, create an organization and its first branch, then invite staff with scoped roles. Cross-tenant access tests must fail closed.

## Milestone 2 — Core POS

Catalog/categories/products/modifiers, tables, order lifecycle, payment methods, transactional checkout, receipt templates/printing, sales history, refunds/voids and idempotency.

Acceptance: realistic peak-hour billing simulation, no duplicate sale on retry, historical bill snapshots remain unchanged after catalog edits.

## Milestone 3 — Management

Dashboard, sales reports, cashbook/expenses, customers, staff management, branch operations and audit views.

## Milestone 4 — Operational modules

Kitchen display, inventory, purchasing, recipe costing, reservations, delivery and optional loyalty.

## Milestone 5 — Offline-first POS

PWA installability, IndexedDB catalog/cache, outbox, idempotent synchronization, conflict resolution, connectivity indicators and recovery tests.

Acceptance: a device can continue supported POS operations through an internet outage, restart without losing queued orders, and sync without duplicate orders/payments.

## Milestone 6 — Production and distribution

Ubuntu installer/deployment guide, backup/restore automation, upgrades, observability, security review, performance/load tests, documentation and release packaging.

## Delivery discipline

Each milestone ends with automated tests, manual acceptance checks, updated documentation and a tagged release. Do not start optional modules while core order/payment correctness or tenant isolation is failing.
