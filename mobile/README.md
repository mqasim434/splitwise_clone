# SplitUp (Flutter)

Mobile client for the Splitwise clone. Same live API as the React web app.

**API:** `https://splitwise-clone.duckdns.org/api`

**Latest APK:** [SplitUp Mobile v1.0.0](https://github.com/mqasim434/splitwise_clone/releases/tag/v1.0.0-mobile)

## Run

```bash
cd mobile
flutter pub get
flutter run
```

Optional: point at a local backend by changing the base URL in `lib/core/api/` (default is the live DuckDNS API).

## What’s included

- Auth (login / register / session) + onboarding
- Groups, members, expenses (equal / exact / percentage)
- Balances, settle up, activity feed
- Friends list + add by email
- Loading skeletons, empty/error states, pull-to-refresh
- Money formatting aligned with web (`$12.00`)

## Build along

Follow **[BUILD_ALONG.md](./BUILD_ALONG.md)** for Days 12–15.

Layout is Provider-oriented: `providers/` + `features/*/data|presentation`.
