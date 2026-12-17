# Flutter build-along (Days 12–15)

You code everything. This is the map. Same backend as web: `https://splitwise-clone.duckdns.org/api`.

Mobile does **not** need CORS (not a browser). Call the HTTPS API directly.

**State management: Provider** (`ChangeNotifier` + `MultiProvider` + `context.watch` / `read`).

Suggested packages:
- `provider` — state
- `dio` — API calls
- `flutter_secure_storage` — JWT (not SharedPreferences)
- `go_router` — navigation + auth redirects
- `intl` — money/date formatting (Day 13+)

---

## Folder structure (Provider)

```
lib/
  main.dart                 # runApp(MultiProvider(...))
  app.dart                  # MaterialApp.router (optional split)
  core/
    api/                    # Dio client, interceptors, base URL
    storage/                # TokenStorage (secure storage)
    theme/                  # colors, text theme
    router/                 # go_router + redirect based on AuthProvider
    utils/                  # helpers (money, initials)
  models/                   # shared models: User, etc.
  providers/                # ChangeNotifiers registered in MultiProvider
    auth_provider.dart
    groups_provider.dart    # Day 13+
    friends_provider.dart   # Day 14
  features/
    auth/
      data/                 # auth_api.dart, auth_repository.dart
      presentation/
        screens/            # login_screen.dart, register_screen.dart
        widgets/            # optional form fields
    home/
      presentation/screens/ # home_screen.dart (welcome + logout)
    groups/ ...             # Day 13
    expenses/ ...           # Day 13
    balances/ ...           # Day 14
    friends/ ...            # Day 14
    activity/ ...           # Day 14
  shared/widgets/           # buttons, loaders reused everywhere
```

**Provider rules of thumb**
- `providers/` → `ChangeNotifier` classes (`AuthProvider`, later `GroupsProvider`)
- `features/*/data/` → API + repository (no UI, no `notifyListeners`)
- `features/*/presentation/` → screens that `context.watch<AuthProvider>()`
- Screens call `context.read<AuthProvider>().login(...)` for actions
- Screens use `context.watch<AuthProvider>()` for `user` / `isLoading` / `error`

---

## Day 12 — Auth UI + integration (Provider)

**Goal:** Login/Register UI + live API in the same day.

**Style tip:** SplitUp indigo/violet is enough; don’t chase pixel-perfect.

### Morning — scaffold + Login UI + login API

1. [ ] Wipe counter app; add: `provider`, `dio`, `flutter_secure_storage`, `go_router`
2. [ ] `core/api` — Dio `baseUrl: https://splitwise-clone.duckdns.org/api`
3. [ ] `core/storage` — `TokenStorage` (save / read / clear)
4. [ ] `features/auth/data` — `AuthApi` + `AuthRepository` (login/register/me)
5. [ ] `models/user.dart` — normalize `_id ?? id`
6. [ ] `providers/auth_provider.dart` — `ChangeNotifier` with:
   - `User? user`, `bool isLoading`, `String? error`, `bool isInitialized`
   - `login`, `register`, `tryRestoreSession`, `logout`
7. [ ] `main.dart` — wrap app in `MultiProvider(providers: [ChangeNotifierProvider(create: (_) => AuthProvider(...))])`
8. [ ] **Build `LoginScreen` UI** — email, password, button, error, link to Register
9. [ ] **Wire login** — button → `read<AuthProvider>().login` → on success go Home; show `error` via `watch`
10. [ ] Smoke test against live API

### Afternoon — Register + session + routing

11. [ ] **Build `RegisterScreen` UI** — name, email, password
12. [ ] **Wire register** — token → Home; no token → Login
13. [ ] `tryRestoreSession()` on startup (token → `GET /auth/me`)
14. [ ] Dio interceptors: attach Bearer; on 401 → `logout` / clear + go Login
15. [ ] `go_router` redirect: not logged in → Login; logged in away from auth pages → Home
16. [ ] `HomeScreen` — “Welcome, {name}” + Logout (`auth.logout()`)
17. [ ] Optional: bottom nav stubs only if auth is done

### Day 12 acceptance
- [ ] Login UI ↔ live API
- [ ] Register UI ↔ live API
- [ ] Kill app → reopen → still logged in
- [ ] Logout + 401 → Login

### Do *not* on Day 12
Groups, expenses, balances, friends. Home stays welcome + logout.

---

## Day 13 — Groups + Expenses

**Goal:** same core loop as web Day 9.

### Checklist
1. [ ] `GET /groups` — list
2. [ ] `POST /groups` `{ name }` — create
3. [ ] `GET /groups/:id` — detail + members
4. [ ] `POST /groups/:id/members` `{ emails: [...] }` — creator only
5. [ ] `GET /groups/:id/expenses` — list
6. [ ] `POST /expense` — equal / exact / percentage (match web body shapes)
7. [ ] Screens: Groups list, Group detail (expenses tab), Add expense form/sheet

### Expense body reminders
```json
{ "description", "amount", "groupId", "paidBy", "splitType": "equal", "participants": ["..."] }
```
```json
{ "...", "splitType": "exact", "splits": [{ "user", "amount" }] }
```
```json
{ "...", "splitType": "percentage", "splits": [{ "user", "percentage" }] }
```

### Acceptance
Create group → add member by email → add expense → see it in the list.

---

## Day 14 — Balances, Settle, Friends, Activity

**Goal:** catch up to web Days 10–11.

### Checklist
1. [ ] `GET /groups/:id/balances` → `{ balances, simplified }`
2. [ ] UI: nets (owes / gets back) + simplified payments
3. [ ] `POST /settlement` `{ group, to, amount }` — `from` is current user
4. [ ] After settle → refresh balances
5. [ ] `GET /groups/:id/activity` — expense + settlement timeline
6. [ ] `GET /friends` + `POST /friends` `{ email }`
7. [ ] Friends screen; wire Activity tab on group detail
8. [ ] Home: counts + recent groups (optional polish)

### Acceptance
Two users, one expense → balances show debt → settle → “all settled” + activity shows payment.

---

## Day 15 — Polish + ship notes

**Goal:** make it demoable.

### Checklist
1. [x] Loading / empty / error states on every screen
2. [x] Pull-to-refresh on lists
3. [x] Money formatting (`$12.50`), consistent with web
4. [x] Keyboard / form validation
5. [ ] Android + iOS (or at least one) smoke test on a device/emulator — skipped
6. [x] Short README in `mobile/`: how to run, API URL, screenshots optional
7. [x] Day 15 challenge post

### Stretch (only if ahead)
- Deep link into a group
- Offline “no network” banner
- Match SplitUp colors from web (indigo / violet)

---

---

## API cheat sheet

Base: `https://splitwise-clone.duckdns.org/api`

| Day | Method | Path |
|-----|--------|------|
| 12 | POST | `/auth/register` |
| 12 | POST | `/auth/login` |
| 12 | GET | `/auth/me` |
| 13 | GET/POST | `/groups` |
| 13 | GET | `/groups/:id` |
| 13 | POST | `/groups/:id/members` |
| 13 | GET | `/groups/:id/expenses` |
| 13 | POST | `/expense` |
| 14 | GET | `/groups/:id/balances` |
| 14 | POST | `/settlement` |
| 14 | GET | `/groups/:id/activity` |
| 14 | GET/POST | `/friends` |

Header for protected routes: `Authorization: Bearer <token>`

---

## Lessons to carry from web

1. Login user uses `id`; `/me` uses `_id` — normalize once.
2. Register may not return token until backend redeploy — then send user to login.
3. Expenses always need a **group** (no direct friend expenses).
4. Only group **creator** can add members.
5. Settlement `from` is always the logged-in user.

---

## Daily rhythm

1. Read that day’s checklist
2. Build one vertical slice end-to-end against live API
3. Smoke test before stopping
4. Optional: short progress note for your challenge post

When Day 12 is done, ask for a review of your auth flow (token storage + 401 handling) before Day 13.
