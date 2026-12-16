# GEMRITE Phase 1 — Neon + Clerk Foundation

**Status:** implementation specification; credentials and live services have not yet been connected.  
**Brand:** Crystal Diamond — faceted crystal lettering, cosmic blue/purple orbital glow.  
**Principle:** “Legacies are more important than prices.”

## Decision

Use a React + TypeScript progressive web app (PWA), Clerk for authentication, Neon PostgreSQL for application data, and Cloudflare Pages for static hosting. Keep the first release within free allowances. Do not introduce paid AI, payment processing, or marketplace payouts until the core account and vault flows are tested.

The existing `gemrite-api-docs` repository is public documentation only. Keep application source code in a separate **private** `gemrite-app` repository when that repository is created. Do not put secrets, customer records, gemstone photos, or private evidence in this public repository.

## Phase 1 deliverable

Establish a secure, testable foundation before adding AI or commerce:

1. Responsive Crystal Diamond landing shell and navigation.
2. Clerk sign-up, sign-in, sign-out, and protected account area.
3. Neon PostgreSQL connection used only by server-side code.
4. Private Gem Vault records scoped to the authenticated Clerk user.
5. Evidence metadata records; actual image bytes stored in private object storage, not PostgreSQL.
6. Ownership timeline and family-story records, private by default.
7. A clear identification disclaimer wherever AI estimates are eventually shown.

## Service responsibilities

| Service | Responsibility | Initial cost target |
|---|---|---|
| GitHub | Version control; private app source repo | Free tier |
| Clerk Hobby | User identity and sessions | $0 within current limits |
| Neon Free | PostgreSQL | $0 within current limits |
| Cloudflare Pages | Static web/PWA hosting | $0 within current limits |
| Cloudflare R2 | Private evidence object storage, later milestone | Usage-based; confirm current allowance before enabling |
| Stripe | Checkout/payouts, later milestone | No activation in Phase 1 |
| AI provider | Photo-based preliminary identification, later milestone | No activation in Phase 1 |

Free plans have quotas and can change. Check each provider's current plan and usage dashboard before launch. Neon Free currently documents 100 CU-hours per project/month, 1 GB storage per project, and scale-to-zero after inactivity. Clerk Hobby currently documents up to 50,000 monthly retained users per app. Cloudflare Pages Free currently documents up to 500 builds/month. These are limits, not uptime or production guarantees.

## Application architecture

- Browser: React + TypeScript PWA. Clerk's publishable key may be used in browser code.
- Server/API: server-side routes verify the Clerk session with Clerk's server SDK before reading or writing private data.
- Database: Neon connection string is server-only. Never prefix it with a browser-exposed variable such as `VITE_`; never send it to the client.
- Authorization: every private query includes the authenticated Clerk user ID in its ownership predicate. Do not trust a user ID supplied by the browser. Add automated cross-user access tests before launch.
- Files: store private object keys and metadata in Postgres; keep image/document bytes in a private object bucket. Use short-lived signed upload/download URLs issued only after authorization.
- Offline: cache only the app shell and explicitly selected non-sensitive public content. Do not cache private vault records or evidence by default on shared devices.

## Data model

The companion migration `migrations/001_initial_schema.sql` creates:

- `app_users`: local profile anchor keyed by Clerk user ID.
- `gems`: user's gemstone records and clearly labelled optional AI estimate fields.
- `gem_evidence`: private evidence metadata linked to a gemstone.
- `ownership_events`: private ownership and provenance timeline.
- `family_stories`: private legacy stories associated with a gemstone.
- `marketplace_listings`: listing state and seller ownership; public listing reads are a separate, explicit server route.

All private records carry an owner Clerk ID. The application server must derive that ID from a verified Clerk session. The initial migration deliberately does not grant browser/database-client access. Before any direct database access from a client is considered, implement and test transaction-scoped authorization/RLS first.

## Honest gemstone identification

The AI experience may provide a preliminary visual assessment and confidence indicators. It must not claim laboratory certification, prove natural versus synthetic status from a photo alone, guarantee authenticity, or promise a sale price. Label values as estimates with date, method, and limitations. Recommend a qualified gemological laboratory for formal identification or grading.

## Phase gates

### Gate 1 — Repository and configuration
- Create private `gemrite-app` repository.
- Add React + TypeScript + PWA starter and basic quality checks.
- Create separate development Clerk and Neon projects.
- Store secrets only in local environment files excluded from Git and in hosting secret settings.

### Gate 2 — Authentication
- Sign-up/sign-in and sign-out work.
- Unauthenticated users cannot open the Vault.
- Server rejects missing/invalid sessions.
- User A cannot read or mutate User B's records.

### Gate 3 — Gem Vault
- Create, read, update, and delete a gemstone record.
- Add private evidence metadata and ownership events.
- Verify owner scoping with at least two test accounts.
- Verify no private data is cached or exposed in public pages.

### Gate 4 — Public website shell
- Apply Crystal Diamond design system consistently.
- Build Home, Identify, Education, Marketplace, Gem Vault, and Legacy navigation.
- Clearly distinguish preview/design sections from working features.

### Gate 5 — Later integrations
Only after Gates 1–4 pass: private object storage, AI identification, marketplace listing moderation, Stripe checkout/payout design, and production security review.

## Acceptance checklist for the first working milestone

- [ ] Private `gemrite-app` repository exists.
- [ ] Local app installs and builds successfully.
- [ ] Clerk sign-up/sign-in/sign-out verified.
- [ ] Neon server connection verified without exposing secrets.
- [ ] Migration applies successfully and schema is inspected.
- [ ] Two-user isolation tests pass.
- [ ] No AI certification or guaranteed valuation claims.
- [ ] No paid service is activated without explicit budget approval.

## Current blocker

No private application repository, Neon project, or Clerk application has yet been verified in this implementation run. The next hands-on step is to create the private app repository and the two free development projects, then connect their environment variables. Do not paste secret keys into chat or commit them to Git.
