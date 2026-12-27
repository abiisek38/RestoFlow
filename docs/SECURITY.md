# Security and tenant isolation

- Enforce authentication on every private API route.
- Authorize every operation against organization membership, branch scope and role permissions.
- Treat organization and branch IDs supplied by the browser as selectors only, never proof of access.
- Use PostgreSQL RLS as defense in depth; tenant context is transaction-local and set only after authorization.
- Use secure, HttpOnly, SameSite cookies; rotate session IDs after login/privilege changes; store only hashed session tokens.
- Hash passwords with Argon2id; rate-limit login and recovery endpoints.
- Validate request bodies, query parameters and path parameters with shared schemas.
- Keep secrets out of source control and browser bundles.
- Log security-relevant events without logging passwords, session tokens or payment secrets.
- Back up PostgreSQL and regularly test restoration.
- Use explicit audit records for staff, permission, settings and financial changes.
- Do not expose this foundation scaffold to the public internet until authentication, authorization, RLS integration tests, HTTPS and backup procedures are complete.
