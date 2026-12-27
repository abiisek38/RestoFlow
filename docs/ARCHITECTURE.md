# Architecture

## High-level topology

```text
Browser / installable PWA
  ├─ React + TypeScript UI
  ├─ IndexedDB local workspace (future offline module)
  └─ Service worker / static assets
           │ HTTPS / JSON API
           ▼
Node.js + Fastify API
  ├─ Authentication and session boundary
  ├─ Organization/branch context
  ├─ Permission checks
  ├─ Domain services and validation
  └─ Audit event recording
           │
           ▼
PostgreSQL
  ├─ Organization-scoped business data
  ├─ Row-level security (RLS)
  └─ Transactional financial records
```

## Technology choices

- Web: React, TypeScript, Vite; Tailwind CSS and a reusable accessible component system.
- API: Node.js 22+, TypeScript, Fastify.
- Persistence: PostgreSQL 16+, Drizzle ORM and versioned SQL migrations.
- Validation/shared contracts: Zod in a shared workspace package.
- Authentication: server-managed opaque sessions in secure, HttpOnly, SameSite cookies; password hashes using Argon2id. No long-lived bearer tokens in browser storage.
- Offline: PWA + IndexedDB; explicit outbox/sync protocol, idempotency keys and conflict rules. Offline is not considered complete until these are implemented and tested.
- Deployment: Ubuntu + systemd services + PostgreSQL + reverse proxy (Caddy or Nginx). Container deployment may be documented later, but is not required.

## Architectural style

Use a modular monolith. Keep domain modules separated by bounded context (identity, organizations, catalog, orders, payments, inventory, reporting) but deploy one API initially. Do not introduce microservices until measured operational needs justify them.

## Authentication database access

Login-by-email must use a narrowly scoped authentication service role or carefully reviewed security-definer function, because a user is not yet authenticated when their account is looked up. Never solve this by exposing unrestricted user-table access to the application role. Session validation must similarly resolve the authenticated user before setting tenant context.

## Multi-tenancy

- `organizations` are tenant boundaries.
- `branches` belong to organizations.
- Users gain access through `memberships`; a user may belong to multiple organizations.
- Business records carry `organization_id`; branch-specific records also carry `branch_id`.
- API requests resolve the active organization from an authorized membership, never from an untrusted organization ID alone.
- PostgreSQL RLS is defense in depth. The API must set tenant context transaction-locally after authorization and must never use a connection with stale tenant context.
- Composite foreign keys should ensure related rows belong to the same organization.

## Data ownership and financial integrity

- Use UUID primary keys and UTC timestamps.
- Store money as integer minor units or exact numeric values; never IEEE floating point.
- Snapshot product name, SKU and unit price on order lines so historical bills do not change when catalog items are edited.
- Completed sales are immutable except through explicit refund/void adjustment records and audit events.
- Every write that changes financial state is transactional and idempotent.

## Offline protocol (design requirement)

- Each client-generated command has a globally unique idempotency key.
- Persist local pending operations in an IndexedDB outbox.
- Server stores processed operation IDs and returns the original result on retry.
- Catalog/settings are versioned; clients know when their cached copy is stale.
- Orders created offline retain client IDs and receive server IDs after sync.
- Conflicts are domain-specific: append-only order events are preferred; never silently overwrite a completed payment or sale.
- Show clear sync state and unresolved conflict indicators to staff.

## Localization

All user-facing strings use translation keys. Organization preferences include locale, timezone and currency. Store canonical timestamps in UTC and format at the edge using organization timezone. Translation dictionaries start with English and Nepali.
