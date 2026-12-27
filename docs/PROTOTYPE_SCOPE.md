# RestoFlow browser prototype scope

## Purpose

Validate the product's main user journeys and interaction design before introducing a database or authentication server.

## Implemented prototype areas

- Local workspace onboarding and editable business profile
- Dashboard overview and quick actions
- POS product selection, cart quantity controls, order type/table, discount and payment method
- Local order creation and order history
- Kitchen tickets with preparing/ready/completed transitions
- Menu/product create, edit and delete
- Table creation and availability toggle
- Basic inventory quantity editing and low-stock flags
- Customer directory
- Expense entry and summary
- Basic sales/expense reports
- Team directory placeholder
- Workspace preferences, theme, currency, language preference and receipt footer
- JSON backup export/import and local data reset

## Current storage behavior

A versioned browser local-storage adapter is used for the prototype. It is intentionally isolated in `apps/web/src/storage.ts` so it can be replaced behind a repository interface later. This is a development convenience, not a production persistence strategy.

## Known limitations

- No real authentication, multi-user access or authorization
- No PostgreSQL connection or server-side API integration
- No cross-device synchronization
- Local storage is not suitable for large/high-volume datasets or guaranteed transaction durability
- Offline conflict resolution and reliable sync are not implemented
- Tax and service charge settings are saved but are not yet applied to order totals
- Language preference is saved; complete English/Nepali translation coverage is not yet implemented
- Staff invitation and granular permissions are placeholders
- Kitchen workflow is a local prototype; no networked kitchen terminal sync
- Inventory is manually maintained; recipe deductions and purchase receiving are not implemented
- Reports are indicative and exclude accounting, refunds, tax settlement and cost of goods
- Receipt printing and thermal printer integration are not yet implemented in this prototype

## Next implementation steps

1. Add IndexedDB storage for larger datasets and resilient offline writes.
2. Add schema/version migrations for local data.
3. Introduce repository interfaces for each domain.
4. Add unit and end-to-end tests for order totals, discounts, stock adjustments and persistence.
5. Build complete localization dictionaries and language switching.
6. Add proper tax/service-charge calculation and printable receipts.
7. Implement PostgreSQL repositories and API while preserving the domain services.
