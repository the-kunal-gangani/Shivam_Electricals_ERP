# Shivam Electricals ERP

Shivam Electricals ERP is a distributor-management system for creating bills,
tracking stock, managing dealers, recording payments, and reporting sales.
The product is designed for an Admin and Staff mobile experience, with
server-side enforcement of prices, permissions, stock rules, and financial
operations.

The product requirements and architecture are defined in
[Shivam Electricals ERP - System Architecture](Shivam%20Electricals%20ERP%20%E2%80%93%20System%20Architecture.pdf).
This README describes what is currently implemented in this repository and how
to work on it safely.

## Product scope

### Current application capabilities

- Admin and Staff sign-in, staff access requests, Admin approval/rejection,
  permissions, and separate dashboards.
- Product browsing and selection, dealer search and account details, balances,
  and (for Admin) full dealer statements and balance adjustments.
- Bill creation, draft pricing/finalization, cancellation, and invoice PDF
  sharing/printing.
- Payment recording with role-aware limits, receipt PDFs, and Admin payment
  voiding.
- Admin returns against finalized bills: dealer credit, refund, or replacement,
  with optional stock restocking.
- Admin sales, collection, profit, outstanding, stock, top-dealer, and staff
  sales summaries; Staff see their own sales summary.
- Outstanding and low-stock lists with pagination.
- A dark electric-blue visual theme shared across authentication and business
  screens.

The backend enforces authentication, permissions, store scope, validation, and
financial/inventory rules. UI visibility is not an authorization boundary.

### Not yet complete

- Full product administration and rate-editing workflows, stock inward and
  adjustment screens, and supplier/purchasing workflows.
- Offline billing and synchronization.
- Flutter interfaces for report exports and broader inventory/stock-ledger
  management.
- Production deployment, backup/restore operations, monitoring, and release
  hardening.

## Architecture

```text
Flutter mobile/web client
        |
        | HTTPS + JSON API
        v
Node.js + Express backend
        |
        +--> MongoDB Atlas
        +--> Firebase Cloud Messaging (planned)
        +--> Email provider (planned)
        +--> Cloudflare R2 backups (planned)
```

### Repository layout

```text
lib/                    Flutter application
  app/                  App bootstrap, routes, and middleware
  core/                 Shared network, session, storage, theme, and UI code
  features/             Feature controllers, repositories, bindings, and views
backend/                Node.js/Express API
  src/config/           Environment and database configuration
  src/middleware/       Auth, roles, validation, errors, and audit helpers
  src/models/           Mongoose models
  src/modules/          Domain modules such as auth and stores
  test/                 Backend API tests
test/                   Flutter tests
```

## Current implementation status

### Implemented

- Flutter app shell using GetX and Material 3.
- Secure token and session storage.
- Role-aware routing and permission-gated Admin and Staff workflows.
- Dio API client with API-error normalization.
- Access-token attachment and refresh-token retry flow.
- Splash, login, staff registration, staff approval/rejection, and logout.
- Admin and Staff dashboards, summaries, sales charts, and report navigation.
- Node.js/Express API with MongoDB persistence.
- JWT authentication, rotating refresh tokens, login/registration rate
  limiting, and protected API routes.
- Staff creation, approval/rejection, updates, password reset, and
  permission enforcement.
- Seed command for the first store and Admin account.
- Product master data with colour variants, paise-based rates, search,
  pagination, role-safe price projections, and rate history.
- Dealer management, balances, ledger, and adjustments.
- Billing, draft finalization, cancellation, and bill PDF sharing/printing.
- Payments, discounts and backdating for Admin, staff-scoped payment lists,
  voids, and receipt PDF sharing/printing.
- Returns from finalized bills, including credit, refund, replacement, and
  stock-restock choices.
- Admin and Staff reports, outstanding dealers, and low-stock browsing.
- Consistent success and error response envelopes.
- Login and registration rate limiting, Helmet, CORS, and request validation.

### Remaining work

- Complete product administration and stock/purchasing screens in Flutter.
- Offline billing and synchronization.
- Report-export UI, push notifications, and web Admin workflows.
- Production deployment and operational hardening, including backups,
  monitoring, and restore testing.

The app and API are not production-ready until deployment and operational
hardening are completed and verified.

## Prerequisites

- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`.
- Node.js 20 or newer.
- npm.
- MongoDB Atlas connection string for running database-backed API features.

## Flutter setup

Install dependencies:

```powershell
flutter pub get
```

Run the app:

```powershell
flutter run
```

The Flutter API base URL defaults to the Android emulator address:

```text
http://10.0.2.2:5000/api/v1
```

Override it for another device or environment:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api/v1
```

## Backend setup

Move into the backend:

```powershell
Set-Location backend
npm install
```

Create a local environment file:

```powershell
Copy-Item .env.example .env
```

Update `backend/.env` with a reachable MongoDB URI and unique random JWT
secrets. Never commit `.env` or real credentials.

Set the `SEED_*` values in `backend/.env`, then create the initial store and
Admin account:

```powershell
npm run seed
```

Start the API:

```powershell
npm start
```

Use the development watcher:

```powershell
npm run dev
```

The API intentionally fails to start if MongoDB cannot be reached. This avoids
running a service that appears healthy while it cannot persist authentication
or business data.

## API conventions

Successful responses use:

```json
{
  "success": true,
  "data": {}
}
```

Errors use:

```json
{
  "success": false,
  "message": "Validation failed.",
  "errors": {
    "field": "Field is required."
  }
}
```

Implemented API endpoint groups:

| Endpoint | Purpose |
| --- | --- |
| `GET /api/v1/hello`, `GET /api/v1/health` | Deployment smoke test and API/database readiness |
| `POST /api/v1/auth/login`, `POST /api/v1/auth/register` | Sign in and request Staff access |
| `POST /api/v1/auth/refresh`, `POST /api/v1/auth/logout`, `GET /api/v1/auth/me` | Token lifecycle and current user |
| `/api/v1/stores` | List assigned stores and Admin route check |
| `/api/v1/users/staff` | Staff creation, listing, approval/rejection, updates, and password reset (permission restricted) |
| `/api/v1/products` | Product search/details, create/edit, variants, rates, and rate history |
| `/api/v1/dealers` | Dealer search/details, create/edit, opening balances, adjustments, and ledger |
| `/api/v1/stock` | Low-stock list, stock inward, adjustments, ledger, and reorder levels |
| `/api/v1/bills` | Shop/dealer references, bill creation/list/details, draft deletion, finalization, and cancellation |
| `/api/v1/payments` | Record/list/details and Admin voiding |
| `/api/v1/returns` | Admin return creation, list, and details |
| `/api/v1/reports` | Admin summaries, daily sales, top dealers, staff sales, outstanding, and exports; Staff summary |

See the route modules under `backend/src/modules/` for request parameters and
permission requirements.

Authenticated shop-scoped requests may include the `X-Store-Id` header. Staff
are restricted to assigned active stores; Admin users may select any active
store or omit the header.

The backend contract must remain compatible with the Flutter API client:
[api_client.dart](lib/core/network/api_client.dart) unwraps the `data` field,
while [api_exception.dart](lib/core/network/api_exception.dart) maps API
errors into one client-side exception type.

## Authentication and authorization

- Passwords are stored as bcrypt hashes, never plaintext.
- Access tokens are short-lived JWTs.
- Refresh tokens are persisted as hashes and rotated on use.
- Disabled users cannot authenticate or use existing access tokens.
- Admin routes use explicit role middleware.
- Staff data responses must omit retail price, cost price, and margin at the
  query/serialization boundary, not only in the Flutter UI.
- The server is the final authority; client-side visibility checks are only a
  usability layer.

## Testing and validation

Run backend tests:

```powershell
Set-Location backend
npm test
```

Check backend JavaScript syntax:

```powershell
Get-ChildItem src -Recurse -Filter *.js | ForEach-Object {
  node --check $_.FullName
}
```

Run Flutter analysis and tests:

```powershell
flutter analyze
flutter test
```

Each phase should be validated before the next phase begins. API behavior
should be tested first, followed by Flutter screens, then an audit against the
phase's “done when” criteria.

## Delivery status and next work

1. **Foundation and master data:** authentication, roles, permissions, stores,
   product data, dealers, staff, and audit support are implemented.
2. **Billing:** bills, draft pricing, cancellation, and invoice PDFs are
   implemented; offline synchronization remains.
3. **Payments and returns:** workflows are implemented in the API and app.
4. **Dashboards and reports:** Admin/Staff dashboards, outstanding and low-stock
   lists are implemented; report-export UI remains.
5. **Inventory workflows:** complete product administration, stock inward,
   adjustments, and supplier/purchasing screens.
6. **Release readiness:** deployment, offline support, backups, monitoring,
   restore/load testing, and user acceptance.

## Release planning

Before a production rollout, confirm the target platforms and supported
languages, any GST/tax requirements for invoices, and whether a web Admin
panel is needed. Configure production API/database credentials and verify the
deployment, backups, restore procedure, and monitoring before distributing a
release build.

## Contribution guidelines

- Keep the Flutter flow as `View -> Controller -> Repository -> ApiClient`.
- Keep reusable session state in permanent services only.
- Keep server authorization independent of client visibility logic.
- Add focused tests for each new behavior and run the relevant validation
  commands before moving phases.
- Do not commit credentials, local `.env` files, generated build output, or
  `node_modules`.
