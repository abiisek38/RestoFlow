# RestoFlow Product Blueprint

## Confirmed decisions

| Dimension | Decision |
|---|---|
| Product name | RestoFlow |
| Initial market | Nepal |
| Business types | All food businesses: restaurants, cafes, tea/khaja shops, bakeries, fast food, hotel dining and similar operations |
| Distribution | Self-hosted |
| Offline | Essential capability, designed into POS from the beginning |
| Languages | English and Nepali initially; extensible localization |

## Product positioning

RestoFlow is a configurable restaurant operations platform. It is not a single-restaurant billing page. A single installation may serve multiple independent restaurant organizations, while an operator may also deploy a dedicated installation for one organization.

## User groups

- Platform operator: manages installation-wide settings and operational health.
- Organization owner: configures the business, branches, staff, modules and reports.
- Branch manager: manages branch operations within granted permissions.
- Cashier/server: creates and manages orders and payments.
- Kitchen staff: receives and updates kitchen tickets.
- Accountant: reviews financial records and reports.

## Product modules

### Foundation
Organizations, branches, memberships, roles, permissions, settings, localization, audit logs and module entitlements.

### Core operations
POS, menu/catalog, order lifecycle, tables, payments, receipts, sales history and refunds.

### Optional modules
Kitchen display, inventory, purchasing, recipe costing, expenses/cashbook, customer CRM, reservations, delivery, loyalty and multi-branch analytics.

### Platform operations
Self-hosted installation, upgrades, backup/restore, diagnostics, licensing/plan controls if commercialized, and integration management.

## Customization model

Each organization can configure identity/branding, currency, locale, timezone, tax behavior, service charge, discounts, receipt layout, order channels, table service, payment methods, menu categories, product variants, modifiers, custom order statuses, enabled modules and staff permissions. Defaults should be sensible, while advanced settings remain discoverable rather than overwhelming new users.

## Nepal-first defaults

- Default currency: NPR (configurable per organization).
- Default locale: English, with Nepali translation support.
- Default timezone: Asia/Kathmandu (configurable).
- Tax configuration must be explicit and configurable; do not hardcode a tax rate or assume every business has the same tax treatment.
- Support cash, bank transfer, QR/digital payment and configurable payment methods without coupling the core to one payment provider.

## Non-goals for the first release

- Full accounting/ERP replacement.
- Direct integrations with every local payment provider.
- Payroll and statutory tax filing.
- Native iOS/Android applications; installable responsive PWA comes first.
