# RestoFlow

A self-hosted, offline-first, configurable restaurant operations platform. Nepal is the first market; the data model and localization system are designed to expand internationally.

## Product principles

1. One platform can host multiple independent restaurant organizations.
2. A restaurant can have multiple branches, users, roles and enabled modules.
3. POS workflows must remain fast and usable during internet outages.
4. Completed financial records are auditable; they are not silently overwritten or deleted.
5. Restaurant-specific behavior belongs in configuration, not hardcoded UI branches.
6. The core installation is self-hostable on Ubuntu with PostgreSQL and Node.js.

## Requirements

- Node.js 22+
- npm 10+

PostgreSQL is not required for the current browser-prototype stage. It will be introduced after the workflows and data model are validated.

## Local development — browser prototype

1. Extract the project ZIP.
2. Open a terminal in the `RestoFlow` folder (the folder containing this `package.json`).
3. Run `npm install`.
4. Run `npm run dev`.
5. Open `http://localhost:5173`.

The prototype stores workspace, products, orders, tables, inventory, customers, expenses and preferences in this browser using a versioned local-storage adapter. The Settings page provides JSON backup export/import and a local reset. Data does not sync between browsers or devices.

> This is a functional prototype, not production software. Browser storage can be cleared and does not provide server-side security, multi-user access, reliable cross-device sync or guaranteed offline transaction durability. Do not use it as the sole recordkeeping system for real business transactions. The next storage milestone will move high-volume records to IndexedDB and then add a repository adapter for PostgreSQL.

## Documentation

- `docs/PRODUCT_BLUEPRINT.md` — product scope and decisions
- `docs/ARCHITECTURE.md` — system design and boundaries
- `docs/IMPLEMENTATION_PLAN.md` — milestones and acceptance criteria
- `docs/SECURITY.md` — tenant isolation and security principles
