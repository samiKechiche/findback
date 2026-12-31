# FindBack — Implementation Plan (10 days)

Status: **Approved and frozen** (2026-12-31). Companion to `docs/requirements.md`
and `docs/architecture.md`.

Baseline at plan start (verified 2026-12-31, commit `3d30c96`): clean working tree,
template counter app, `flutter analyze` → No issues found, `flutter test` → all
pass. Nothing of FindBack itself is implemented yet.

## Ground rules

1. The app must **run at the end of every day** (AGENTS.md).
2. Every milestone closes with the gate: `dart format .` → `flutter analyze` →
   `flutter test`, then a git commit.
3. Scope is frozen by `docs/requirements.md` §9. Anything new requires discussion
   first.
4. Days 9–10 are genuine slack: if a feature slips, it is cut or reduced per the
   cut-list in §4, never rushed.

## 1. Milestone dependency graph

```
Day 1 Skeleton + Firebase config ──► Day 2 Models ──► Day 3 Auth ──► Day 4 Listing data
                                                                          │
             ┌────────────────────────────────────────────────────────────┘
             ▼
Day 5 Core UI (Dashboard/Explore/Create/My Reports)
             │
             ▼
Day 6 Details + claim submission ──► Day 7 Claim decisions + Profile
                                                          │
             ┌────────────────────────────────────────────┘
             ▼
Day 8 Rules hardening + two-account security testing
             │
             ▼
Day 9 Integration & bug fixing ──► Day 10 Demo preparation (buffer)
```

Hard dependencies: auth (D3) blocks every authenticated screen; the listing data
layer (D4) blocks all listing UI (D5–6); the claim workflow (D6–7) needs listings
and auth; rules hardening (D8) needs the workflows it protects. Models (D2) need
only the skeleton but are deliberately early: everything else consumes them.

## 2. Day-by-day schedule

### Day 1 — Project skeleton and Firebase configuration
**Goal:** a running app shell with a live Firebase connection.
**Tasks:**
1. Add dependencies: `provider`, `firebase_core`, `firebase_auth`, `cloud_firestore`.
2. `flutterfire configure` → generates `lib/firebase_options.dart` **only**.
3. Create project files: `firestore.rules` (Day-1 draft with default-deny, core
   ownership rules and the schema key allowlists — `hasAll`/`hasOnly` — so no
   unvalidated schema ever ships), `firestore.indexes.json` (the 4 composite
   indexes), `firebase.json` (maps rules + indexes). Deploy via
   `firebase deploy --only firestore:rules,firestore:indexes` (console paste as
   fallback). Create the Firestore database in production mode first.
4. Android: add `<uses-permission android:name="android.permission.INTERNET"/>`
   to `android/app/src/main/AndroidManifest.xml` (release builds need it; only the
   debug manifest has it today).
5. App shell: Material 3 theme; `main.dart` (init + MultiProvider); `app.dart`
   auth-gate stub; `home_screen.dart` with bottom NavigationBar (Dashboard,
   Explore, My Reports, Profile), FAB, and Drawer (incl. Claims, Create, Logout);
   placeholder screens; splash stub.
6. Replace the template counter test with an app smoke test.
**Deliverables:** app runs on the emulator showing the nav shell; Firestore
reachable; rules + indexes deployed; folder structure created.
**Validation:** `flutter pub get` OK; `flutter analyze` clean; `flutter test` green;
manual run. **Depends on:** nothing.

### Day 2 — Domain models (pure Dart)
**Goal:** the complete, tested domain layer.
**Tasks:** all 4 enums (+ `label`/`icon`/`isDecided`); `UserProfile`, `Claim`,
`AuthSession` (pure-Dart auth-state snapshot); abstract `Listing` +
`LostItem`/`FoundItem` with polymorphic behavior
(`canBeClaimedBy`, `canBeManuallyResolved`, `canBeClosed`, `typeLabel`);
`Listing.fromMap` factory; `toMap`/`fromMap` with plain Dart types only.
**Deliverables:** `lib/models/*`, unit tests for serialization round-trips, the
fromMap dispatch, and per-type behavior.
**Validation:** gate green; model tests cover every model. **Depends on:** Day 1
(folder structure only).

### Day 3 — Authentication
**Goal:** register, log in, reset password, log out — live against Firebase Auth.
**Tasks:** `AuthRepository` (+ `FirebaseAuthRepository`, mapping Firebase `User` →
`AuthSession` at the boundary, plus `createProfileForExistingUser` for recovery);
`AuthProvider` (phases: loading/in/out; profile load via `loadProfile` — if `null`,
routes to Complete Profile recovery screen); Login screen (validation, errors,
forgot-password); Registration screen (creates Auth user + private `users/{uid}`
doc, with **failure-recovery cleanup**: if the profile write fails, attempt to
delete the just-created Auth user and rethrow so the user can retry; if deletion
also fails, the orphaned account is handled at next sign-in — see
`docs/requirements.md` W1); **Complete Profile recovery screen** (display name +
optional phone, email pre-filled read-only); Splash gate wired in `app.dart`;
logout in Drawer.
**Deliverables:** auth flow end-to-end on the emulator; widget smoke test for
login; Complete Profile recovery screen works; fakes for `AuthRepository` +
provider test.
**Validation:** gate green; manual register/login/logout/reset round-trip;
simulate profile-write failure (airplane mode) → cleanup succeeds → retry works;
simulate crash after Auth creation (manually delete users/{uid}) → sign in →
Complete Profile screen appears → submit → Dashboard.
**Depends on:** Days 1–2.

### Day 4 — Listing data layer
**Goal:** all listing reads/writes work through the repository.
**Tasks:** `ListingRepository` (+ Firestore impl with Timestamp/enum conversion
helpers); queries 1–2 (§8 architecture); `ListingsProvider` (stream subscriptions,
client-side search/type/category filtering, `createListing`); in-memory fake
repository; provider tests (filtering, creation state, error surfacing).
**Deliverables:** data layer complete; provider tests green.
**Validation:** gate green; manual smoke via temporary debug screen if needed.
**Depends on:** Days 2–3.

### Day 5 — Core UI
**Goal:** the listing loop is usable end-to-end.
**Tasks:** Dashboard (greeting, 3 stat cards from existing streams, quick actions);
Explore (search field, type filter, category chips, live card list);
`CreateListingScreen` (one form, segmented Lost/Found, validation);
My Reports (status badges, entries); `ListingCard`, `StatusBadge`,
`CategoryChips`, `EmptyState`; loading/error/empty states throughout.
**Deliverables:** create → see it in Explore and My Reports, live.
**Validation:** gate green; manual create/browse/filter round-trip with a seeded
listing from a second account (Firebase console or the app).
**Depends on:** Day 4.

### Day 6 — Listing details and claim submission
**Goal:** the claim pipeline exists and is private.
**Tasks:** `ListingDetailScreen` (polymorphic owner/visitor rendering; resolved/
closed banner; "N pending claims" badge for owners); `ClaimRepository` (+ impl:
queries 3–4, `submitClaim` fetching the listing to derive `listingOwnerId`/
`listingTitle`); `ClaimsProvider`; claim form (message + optional deliberate
contact share); Claims screen with Received/My Submitted tabs (read-only views).
**Deliverables:** a second account can claim a found item; the owner sees it.
**Validation:** gate green; manual claim submission between two accounts; claim
visible only to participants.
**Depends on:** Days 3–5.

### Day 7 — Claim decisions, transaction and profile
**Goal:** the core business rule is live.
**Tasks:** `acceptClaim` transaction (§9 architecture) + `rejectClaim`; accept
dialog with optional handover note; inactive-claim rendering with explanation and
no actions (**derived** in `ClaimsProvider` via `isActionable`, joining against
`ListingsProvider` streams — inactivity is never persisted); owner status actions
(mark recovered, withdraw) in My Reports and details; `ProfileScreen`
(view/edit displayName + phone via `updateProfile`, logout).
**Deliverables:** accept → claim accepted AND listing resolved atomically; reject
works; lost recover + withdraw work; profile editable.
**Validation:** gate green; full manual claim cycle; double-tap accept produces a
clean error, not corruption.
**Depends on:** Day 6.

### Day 8 — Security rules hardening + two-account testing + emulator Rules tests
**Goal:** every rules invariant from `docs/requirements.md` §8 is deployed and
verified adversarially, with automated regression tests for critical paths.
**Tasks:** finalize `firestore.rules` (schema key allowlists, profile-consistency
   name checks, field type/size validation, `getAfter()` atomicity coupling,
   field-level `hasOnly` immutability, transition locks, participant-only claim
   reads); **write a minimal Firebase Emulator Security Rules test suite
   (JavaScript/TypeScript) covering the 10 critical cases below**; deploy rules
   to emulator; run the test suite (CI-style); run the full two-account manual
   matrix (§3 below) on emulator + second login; fix findings.
**Deliverables:** hardened rules deployed; **emulator test suite committed and
   passing**; manual matrix results recorded; fixes applied.
**Validation:** gate green; emulator Rules test suite passes; every "must fail"
scenario fails; every "must succeed" scenario succeeds. **Depends on:** Days 6–7.

#### Committed Emulator Security Rules Test Suite (minimal, ~10 cases)
1. A user cannot read another user's private profile (`users/{otherUid}`).
2. A user cannot read a claim where they are not a participant.
3. A user cannot create a listing with arbitrary extra fields (schema allowlist).
4. A user cannot claim their own found listing.
5. A user cannot create a claim on a lost listing.
6. A listing owner cannot change immutable listing content (title, description, etc.).
7. A claim owner cannot modify claimant-owned fields after creation.
8. A found listing cannot be resolved without the matching accepted claim (`getAfter`).
9. A claim cannot be accepted without atomically resolving its listing (`getAfter`).
10. A legitimate claim submission and acceptance succeeds (happy path).
Keep the suite small and fast; prioritize these security cases over cosmetic UI
polishing if necessary. Two-account manual testing remains required.

### Day 9 — Integration and bug fixing
**Goal:** the complete user journey is stable for strangers.
**Tasks:** full two-user end-to-end pass (register both → both report → claim →
accept → verify claim/listing states → recover/close → profile edit → logout);
edge cases (empty states, offline errors, stale screens after decisions, rapid
double-submits); fix everything found; re-run the full suite; update the README
status table.
**Deliverables:** journey passes cleanly; zero known defects.
**Validation:** gate green; journey manual pass. **Depends on:** Day 8.

### Day 10 — Demonstration preparation (buffer)
**Goal:** a convincing, reproducible demo.
**Tasks:** seed realistic demo data through the app (two accounts, mixed
lost/found/categories/statuses); fresh-install flow check; final clean build
(`flutter clean && flutter pub get && flutter analyze && flutter test`); README
status finalized; exam talking points (architecture sentence, the transaction, the
`getAfter()` rules, the fromMap factory, fakes-for-tests rationale); optional AVD
snapshot as a demo backup.
**Deliverables:** demo-ready app + data + updated docs.
**Depends on:** Day 9.

## 3. Two-account testing matrix (Days 8–9)

Accounts: **A** (finder/owner) and **B** (claimant), on emulator + second login.

| # | Scenario | Expected |
|---|---|---|
| S1 | B registers/logs in; A registers/logs in | both land on Dashboard |
| S2 | A creates a lost report and a found report | visible in Explore (B) and My Reports (A) |
| S3 | B claims A's found item (with contact info) | claim pending; A sees it under Received; B under My Submitted |
| S4 | B opens own listing → claim button | absent (self-claim blocked in UI) |
| S5 | B submits a claim via API/path manipulation on own listing | **rejected by Rules** |
| S6 | B submits a claim on a lost item | impossible (button absent); direct attempt **rejected by Rules** (`type != 'found'`) |
| S7 | A accepts B's claim (+ handover note) | claim `accepted`, listing `resolved` **atomically**; B sees note |
| S8 | Second pending claim by C on same listing, then S7 | C's claim shows **inactive** with explanation; any decision attempt **rejected by Rules** |
| S9 | A double-taps accept / two devices accept | one succeeds; the other gets a clean error, state consistent |
| S10 | A withdraws an open listing (lost + found) | status `closed`; gone from Explore; visible in My Reports |
| S11 | A marks a lost item recovered | status `resolved` |
| S12 | B opens a resolved listing from a stale link | "no longer available" banner, no actions |
| S13 | B tries reading A's profile doc / non-participant claim | **denied by Rules** |
| S14 | B edits claim message after creation | impossible in UI; direct attempt **rejected by Rules** (immutable fields) |
| S15 | Password reset for B | email received; login with new password works |
| S16 | Malicious client creates a listing/claim/profile with an **extra field** (e.g. `isAdmin: true`) | **rejected by Rules** (schema key allowlist `hasOnly`) |
| S17 | Malicious client creates a listing with invalid sizes (title 2 chars, description 9 chars, future `eventDate`) | **rejected by Rules** (type/size/time validation) |
| S18 | Registration interrupted after Auth user creation (profile write fails) | Auth user deleted by cleanup; retry succeeds; no orphaned account |
| S19 | A updates profile `displayName`, then creates a listing | new listing carries the **new** name (consistency check passes) |
| S20 | Malicious client resolves found listing via direct update with a wrong/fabricated `resolvedClaimId` | **rejected by Rules** (`getAfter()` claim cross-check fails) |

## 4. Risk management and cut-list

If behind schedule, reduce in this order (core loop is never cut):
1. Dashboard stat cards → simple greeting + quick actions.
2. Password reset button (keep the repository method).
3. Profile editing → read-only profile.
4. Claim history grouping → flat lists with badges.
5. Emulator Security Rules test suite (now committed for Day 8 — never cut;
   minimal 10 cases, fast to run).

Core that is never cut: auth, listing create/browse/detail, claim submit, accept/
reject transaction, ownership rules, two-account verification, **emulator Rules
tests**.

Known schedule risks: Firebase project creation needs a Google account and browser
login (Day 1 blocker — resolve first); the toolchain is very new (Flutter 3.47 /
AGP 9.1), so Day 1 deliberately proves the whole build+deploy path early; the
transaction + rules interplay (Days 6–8) is the deepest technical area and is
front-loaded mid-week with Days 9–10 behind it. Emulator Rules tests add a small
Day 8 workload but are bounded (10 focused cases) and prevent regressions.

## 5. Commands reference

```bash
# daily quality gate (every milestone)
dart format .
flutter analyze
flutter test

# run / test on device
flutter emulators --launch Pixel_9a     # or any attached device
flutter run

# Firebase (Days 1 and 8)
flutterfire configure                   # generates lib/firebase_options.dart ONLY
firebase deploy --only firestore:rules,firestore:indexes

# final clean verification (Day 10)
flutter clean && flutter pub get && flutter analyze && flutter test
```
