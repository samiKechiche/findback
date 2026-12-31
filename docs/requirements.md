# FindBack — Requirements

Status: **Approved and frozen** (2026-12-31). This document is the single source of
truth for what FindBack must do. Changes require explicit agreement before implementation.

---

## 1. Overview

FindBack lets people report lost belongings, publish found belongings, browse and
search reports, submit ownership claims on found items, and coordinate the return
of an item between finder and owner. The application targets Android, uses Firebase
Authentication and Cloud Firestore, and must be completed and reliable within a
10-day implementation window. Scope discipline outweighs feature richness.

## 2. Functional requirements

| ID | Requirement |
|---|---|
| FR-1 | Users can register with display name, email and password. |
| FR-2 | Users can log in with email and password. |
| FR-3 | Users can request a password reset email. |
| FR-4 | Users can log out. |
| FR-5 | Users can create a **lost** report: title, category, description, location, date. |
| FR-6 | Users can create a **found** report with the same fields. |
| FR-7 | Users can browse all **open** listings in a single chronological feed (Explore). |
| FR-8 | Users can search listings by text and filter by type (lost/found) and category. |
| FR-9 | Users can view listing details. |
| FR-10 | Users can submit an ownership claim on a **found, open** listing they do **not** own, including a proof-of-ownership message and optionally shared contact information. |
| FR-11 | Listing owners can view all claims received on their found listings. |
| FR-12 | Listing owners can **accept** or **reject** a pending claim while the listing is open. Accepting a claim resolves the listing atomically. |
| FR-13 | Lost-item owners can mark a lost item as **recovered** (resolved). |
| FR-14 | Owners (lost and found) can **close / withdraw** an open listing. |
| FR-15 | Users can see their own reports (My Reports) with status, and act on them (FR-12/13/14). |
| FR-16 | Users can see claims they submitted ("My Submitted Claims") with status. |
| FR-17 | Claims that are pending while their listing becomes resolved or closed appear **inactive** with a clear explanation and no decision actions. Inactivity is **derived at runtime** from the listing's current state (never persisted on the claim — its status stays `pending`). |
| FR-18 | Users can view and edit their profile (display name, optional phone number). Email is fixed. |
| FR-19 | Contact exchange is deliberate only: the claimant may share contact info in the claim; the owner may add a handover note when accepting. Only the two participants can read these. |

## 3. Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-1 | **Privacy:** profiles are private to their owner. No private data is ever publicly readable. Public documents contain display names only. |
| NFR-2 | **Enforced security:** all ownership, participation and transition rules are enforced by Firestore Security Rules and transactions — never by UI checks alone. |
| NFR-3 | **Integrity:** claim acceptance and listing resolution happen in one atomic Firestore transaction; rules cross-validate both writes with `getAfter()`. |
| NFR-4 | **Usability:** Material 3, clear status badges, empty states, loading states, friendly error messages. |
| NFR-5 | **Maintainability:** layer-first architecture; models are pure Dart; Firebase access confined to the repository layer. |
| NFR-6 | **Testability:** providers are unit-testable against fake repositories without Firebase. |
| NFR-7 | **Performance:** Firestore queries use at most one `where` plus `orderBy`; search/type/category filtering is client-side over small datasets (documented trade-off). |
| NFR-8 | **Reliability:** the app must run at the end of every development day. |
| NFR-9 | **Language/platform:** English UI; Android only. |

## 4. Screen requirements

| # | Screen | Requirements |
|---|---|---|
| 1 | **Splash** | Shown while authentication state is being determined; routes to Login or Home. |
| 2 | **Login** | Email + password, validation, error display, "Forgot password" (FR-3), link to Registration. |
| 3 | **Registration** | Display name, email, password (+ confirm); creates the Auth user and the private profile document. |
| 4 | **Home shell** | Scaffold with **bottom NavigationBar** (Dashboard, Explore, My Reports, Profile), a FAB for creating a report, and a **navigation drawer** (Dashboard, Explore, Create report, My Reports, Claims, Profile, Logout). |
| 5 | **Dashboard** | Greeting; three stat cards (my open reports, pending claims received, claims submitted); quick actions "Report lost item" / "Report found item"; shortcut to Claims. |
| 6 | **Explore** | Search field; type filter (All / Lost / Found); category chips; chronological cards (title, badge, category, location, relative date, owner name). |
| 7 | **Listing details** | Full listing info + status badge. For other users on open found items: claim button. For the owner: status actions per type (FR-12–14) and a link to received claims (found items). Resolved/closed listings show a "no longer available" banner with actions disabled. |
| 8 | **Create report** | One form serving both types (segmented Lost/Found selector), title, category dropdown, description, location, date picker, validation, submit. |
| 9 | **My Reports** | The user's own listings with status badges; owner actions (mark recovered for lost, withdraw for both, manage claims for found). |
| 10 | **Claims** | Two tabs: **Received** (claims on my listings) and **My Submitted**. Full history with pending/accepted/rejected badges; pending claims on a non-open listing appear inactive with explanation (FR-17); accept (with optional handover note) / reject actions when valid. |
| 11 | **Profile** | Display name (editable), phone (optional, editable), email (read-only), logout. |

## 5. Application workflows

**W1 — Registration.** Create Auth user (email/password) → set the Auth display
name (best effort) → write the private `users/{uid}` document → navigate to Home.

*Failure recovery:* if the Auth user is created but writing the Firestore profile
document fails (network error, rules rejection, crash), the repository **attempts
to delete the just-created Auth user** before rethrowing. If deletion succeeds,
the user sees "Registration failed, please try again" and can retry normally — the
email is not permanently consumed. If deletion also fails (or the app crashes
mid-flow), the account remains authenticated but has no `users/{uid}` document.
The app detects this **orphaned state at next sign-in** (`AuthRepository.loadProfile`
returns null) and routes the user to a **Complete Profile recovery screen** — NOT
the normal registration flow (which would fail with "email already in use"). This
screen creates the missing `users/{uid}` document using the existing authenticated
UID and email (pre-filled, read-only). After successful profile creation, the user
proceeds to the Dashboard. No Cloud Functions, no custom backend. The recovery
screen is a simple form with display name + optional phone; email is shown but not
editable.

**W2 — Login / password reset.** Standard Firebase Auth flows; reset sends an email.

**W3 — Create listing (lost or found).** Validated form → repository creates a
`listings` document with `ownerId`, denormalized `ownerName` (verified against the
profile by Security Rules), `status: open`, `createdAt = server time`.

**W4 — Explore.** One live stream of open listings ordered by `createdAt desc`;
search/type/category filters applied client-side in the provider.

**W5 — Submit claim.** Only on found + open + not-own listings (UI hides the
button; Rules reject any attempt). The repository fetches the listing to copy
`listingOwnerId` and `listingTitle`, sets `status: pending`, and stores the
claimant's name (verified against the profile) and optional shared contact.

**W6 — Decide claim.**
- *Accept* — one Firestore transaction: read the claim (must be `pending`) and the
  listing (must be `open` and owned by the caller) → write claim `accepted` +
  `decidedAt` + optional handover note → write listing `resolved` +
  `resolvedClaimId = this claim`. If any check fails, nothing is written and the UI
  shows the reason.
- *Reject* — claim becomes `rejected` with `decidedAt`; listing unchanged.

**W7 — Inactive claims.** Once a listing is `resolved` or `closed`, its remaining
pending claims are frozen: Security Rules reject all updates; the UI labels them
inactive, explains that the listing is no longer available, and offers no actions.

**W8 — Resolve / close listing.** Lost: owner marks recovered (`resolved`). Found:
`resolved` only through W6-accept; owners may also `close` (withdraw) an open
listing of either type.

**W9 — Contact exchange.** Handover coordination uses only deliberately shared
data: claimant contact (written at submission) and owner handover note (written at
acceptance), both readable exclusively by the two participants.

## 6. Firestore entities and fields

All three collections are top-level. "Visibility" = who may read; "Written by" =
who may create/mutate, per Security Rules.

### `users/{uid}` — private
| Field | Type | Required | Visibility | Written by |
|---|---|---|---|---|
| `displayName` | string (2–40) | **yes** | owner only | owner (create; editable) |
| `email` | string | **yes** | owner only | owner at create (must equal Auth email); immutable |
| `phone` | string (0–30, empty = none) | **no** (may be absent, null or empty — treated identically as "no phone") | owner only | owner (optional, editable) |
| `createdAt` | timestamp | **yes** | owner only | set at create = server time; immutable |

**Exact key sets (enforced by Rules on create):** required
`{displayName, email, createdAt}`, allowed (may also contain) `{phone}` — nothing
else; `request.resource.data.keys()` must `hasAll` the required set and `hasOnly`
the union. On update, only `displayName` and `phone` may change.

Public identity is denormalized as `ownerName` on listings and `claimantName` on
claims. Rules validate both against the writer's **own** profile — a **profile
consistency check**, not identity verification: users choose their own display
names and may legitimately share a name with another user. Public display names
are **not verified legal identities** and must never be treated as proof of
identity (see §8, note 2).

### `listings/{listingId}` — readable by any signed-in user
| Field | Type | Required | Notes |
|---|---|---|---|
| `type` | string | **yes** | `'lost'` \| `'found'`; immutable |
| `ownerId` | string (uid) | **yes** | immutable; = Auth uid at create |
| `ownerName` | string (2–40) | **yes** | denormalized; consistency-checked vs own profile at create; immutable |
| `status` | string | **yes** | `open` \| `resolved` \| `closed`; `open` at create; transitions per §7 |
| `title` | string (3–80) | **yes** | immutable in v1 |
| `description` | string (10–1000) | **yes** | immutable in v1 |
| `category` | string | **yes** | enum name from the 8-value whitelist; immutable in v1 |
| `location` | string (3–120) | **yes** | free text; immutable in v1 |
| `eventDate` | timestamp | **yes** | when it was lost/found; not in the future; immutable in v1 |
| `createdAt` | timestamp | **yes** | = server time (`request.time`) at create; immutable |
| `updatedAt` | timestamp | **no** (absent until first status change) | set on status changes only |
| `resolvedClaimId` | string \| null | **no** (`null`/absent until resolution) | found items only; set by the acceptance transaction |

**Exact key sets (enforced by Rules on create):** required
`{type, ownerId, ownerName, status, title, description, category, location,
eventDate, createdAt}`, allowed additionally `{updatedAt, resolvedClaimId}` —
nothing else; keys must `hasAll` the required set and `hasOnly` the union. Because
listing documents are readable by every signed-in user, this allowlist is the
primary defense against a malicious client smuggling arbitrary fields into
publicly readable storage.

### `claims/{claimId}` — readable only by claimant + listing owner
| Field | Type | Required | Notes |
|---|---|---|---|
| `listingId` | string | **yes** | immutable; must reference a found, open listing at create |
| `listingOwnerId` | string | **yes** | denormalized from the listing; **verified against it by Rules**; immutable |
| `listingTitle` | string (3–80) | **yes** | denormalized; must match the listing at create; immutable |
| `claimantId` | string (uid) | **yes** | immutable |
| `claimantName` | string (2–40) | **yes** | denormalized from own profile; consistency-checked at create; immutable |
| `message` | string (10–1000) | **yes** | proof of ownership; immutable after create |
| `claimantContact` | string (0–200, empty = none) | **no** (absent, null or empty = "not shared") | **deliberately shared** by claimant; immutable after create |
| `status` | string | **yes** | `pending` at create → `accepted` \| `rejected` |
| `ownerHandoverNote` | string (0–300, empty = none) | **no** (`null`/absent until acceptance) | written only with acceptance |
| `createdAt` | timestamp | **yes** | = server time (`request.time`) at create |
| `decidedAt` | timestamp | **no** (`null`/absent until decision) | set with the decision |

**Exact key sets (enforced by Rules on create):** required
`{listingId, listingOwnerId, listingTitle, claimantId, claimantName, message,
status, createdAt}`, allowed additionally `{claimantContact, ownerHandoverNote,
decidedAt}` — nothing else; keys must `hasAll` the required set and `hasOnly` the
union.

## 7. Status transitions

### Listings
| Type | From → To | Trigger | Actor |
|---|---|---|---|
| lost | `open → resolved` | "Mark as recovered" | owner |
| lost | `open → closed` | withdraw | owner |
| found | `open → resolved` | **accepted claim only** (atomic transaction; `resolvedClaimId` must reference the accepted claim) | — |
| found | `open → closed` | withdraw | owner |

`resolved` and `closed` are terminal; `ownerId`, `type` and listing content are
immutable in v1; no listing is ever deleted. All transitions are enforced by
Security Rules, not only by the UI.

### Claims
| From → To | Conditions | Actor |
|---|---|---|
| `pending → accepted` | Listing is `open`; performed in the transaction that also resolves the listing with this claim's id | listing owner |
| `pending → rejected` | Listing is still `open`; no handover note | listing owner |

Pending claims on a `resolved`/`closed` listing are **frozen** (inactive): Rules
reject every update; the UI explains why (FR-17). Claims are never deleted.
**Inactivity is derived, never persisted:** the claim document's `status` remains
`pending`; the app determines inactivity by joining the claim's `listingId`
against the listing's *current* state (see FR-17 and `docs/architecture.md` §6,
ClaimsProvider).

## 8. Validation and security requirements

### Form validation (UI layer)
Email format; password ≥ 6 chars; title 3–80; description 10–1000; location 3–120;
message 10–1000; date not in the future; category required; type selected.

### Firestore Security Rules (authoritative)
1. **Default deny.** Everything not explicitly allowed below is rejected.
2. **Schema allowlists (all collections, on create):** the document's key set is
   validated explicitly — `keys().hasAll([...])` for the required fields of §6 and
   `keys().hasOnly([...])` for the allowed union. Arbitrary extra fields are
   rejected, even for the legitimate owner. This matters most for `listings`,
   which every signed-in user can read: no client can smuggle extra data into
   publicly readable storage.
3. **Users:** read/write only by the owner. Create requires `email == auth.token.email`,
   `displayName` a 2–40-char string, a server timestamp for `createdAt`, and the
   §6 key allowlist (`phone` optional). Updates may change only `displayName`
   and `phone`, and only to valid values (field-level `hasOnly` + type/size
   checks). No delete.
4. **Listings read:** any signed-in user (documents contain no private data).
5. **Listings create:** §6 key allowlist; `ownerId == auth.uid`; `ownerName` must
   equal the writer's own profile `displayName` (**profile consistency check** —
   see note 2 below); `type` whitelisted; `status == 'open'`; `resolvedClaimId ==
   null`; `category` from the 8-value whitelist; `title` 3–80 chars,
   `description` 10–1000, `location` 3–120 (all strings); `eventDate` a timestamp
   not in the future; `createdAt == request.time`.
6. **Listings update:** owner only, only while `open`, only the fields
   `{status, resolvedClaimId, updatedAt}` (content immutable), and only the legal
   transitions of §7. Found → `resolved` additionally requires — via **`getAfter()`**
   — that the referenced claim is `accepted` **after the batch** and that the
   claim's `listingId` points back to this listing. This makes it impossible to
   resolve a found item without (or with the wrong) accepted claim, and impossible
   to accept a claim without resolving its listing: the two writes must be one
   atomic transaction.
7. **Claims read:** only `claimantId` or `listingOwnerId` (participants). Contact
   details therefore reach only the people involved.
8. **Claims create:** §6 key allowlist; `claimantId == auth.uid`; `claimantName`
   must equal the writer's own profile `displayName` (profile consistency check);
   `status == 'pending'`; `decidedAt == null`; `ownerHandoverNote == null`;
   `message` 10–1000 chars; `claimantContact` ≤ 200 chars if present; the
   referenced listing must be `found` + `open`; its `ownerId` must differ from the
   claimant (**no self-claims**) and must equal the denormalized `listingOwnerId`;
   `listingTitle` must match the listing; `createdAt == request.time`.
9. **Claims update:** listing owner only (re-verified against the listing), claim
   still `pending`, listing still `open` (freezes inactive claims), only the fields
   `{status, decidedAt, ownerHandoverNote}` — **claimant-owned fields are
   immutable after creation**. Accept requires `getAfter(listing).status ==
   'resolved'` and `getAfter(listing).resolvedClaimId == <this claim id>`;
   reject requires no handover note. Values are type- and size-checked
   (`ownerHandoverNote` ≤ 300 chars, `decidedAt` a timestamp).
10. **No delete rules anywhere** — deletes are denied by default in v1.

**Note 1 — optional-field convention (precise):** in Firestore Security Rules,
optional fields are validated via `request.resource.data.get('fieldName', null)`.
This safely returns `null` when the field is absent, avoiding evaluation errors.
The following forms are all accepted and treated identically as "not set":
- field **absent** from the document
- field present with value `null`
- field present with empty string `''` (string fields only)

Empty strings are **meaningful only for optional string fields** (`phone`,
`claimantContact`, `ownerHandoverNote`). Optional timestamps (`decidedAt`,
`updatedAt`) and optional IDs (`resolvedClaimId`) may be absent or `null`, but
never an empty string. Required fields must be present with their exact expected
type and constraints.

**Note 2 — display names are not identity.** The `ownerName`/`claimantName`
consistency checks against the writer's own profile prevent only *stale or
mismatched* denormalized names — they are **not** an anti-spoofing mechanism.
Users legitimately choose their own display names and may share a name with
another user; public display names are not verified identities and must not be
treated as proof of identity. Real authorization is always by `ownerId` /
`claimantId` / `listingOwnerId` (UIDs), never by name.

Known limitation (documented, accepted): Security Rules cannot run queries, so
"duplicate pending claim by the same claimant on the same listing" cannot be
rejected by Rules alone. It is prevented app-side (the claim form is disabled when
the user's own pending claim on that listing exists); a duplicate, if it occurred,
is harmless and rejectable by the owner.

## 9. Out of scope (v1 — explicitly excluded)

- In-app chat and any messaging beyond the claim fields above
- Push notifications
- Google Maps / geolocation
- AI-powered item matching
- Payments
- Administrator dashboards
- Image upload (text descriptions only)
- Deleting listings or claims (statuses replace deletion)
- Re-opening resolved/closed items; editing listing content after creation
- Changing the account email
- Cloud Functions or any custom backend
- iOS / web builds; multiple languages
