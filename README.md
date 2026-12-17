# GigTasks: a task manager for gig workers

A Flutter app for delivery partners on Blinkit, Zepto, Swiggy, Zomato and similar platforms. They can plan jobs, track payouts and ratings, and see **what they actually earn after fuel**.

Built with **Clean Architecture**, **BLoC** (flutter_bloc), **Firebase Authentication** and **Cloud Firestore**, with Firestore's offline cache as local storage.

<p>
  <img src="docs/screenshots/01-onboarding.png" width="200" alt="Start screen">
  <img src="docs/screenshots/04-daily-goal.png" width="200" alt="My tasks with daily goal">
  <img src="docs/screenshots/05-worth-it-preview.png" width="200" alt="Worth-it preview in the job editor">
  <img src="docs/screenshots/06-payouts.png" width="200" alt="Payouts with real earnings">
</p>

---

## ⭐ Main feature: Real Earnings

### The problem
Gig apps show riders the **payout** for a job, but not what's left of it:

- **Fuel is a hidden cost.** A ₹65 order that needs a 6 km ride can be worth almost nothing once fuel and bike wear are counted.
- **Riders can't compare jobs or platforms.** Someone working for both Blinkit and Zepto has no easy way to tell which one pays better per km.
- **Daily targets are kept in their heads.** Most riders aim for a daily amount (rent, EMI) but can't see how close they are.

### The solution
Real Earnings uses data the app already has (payout, distance and platform) and turns it into a decision aid.

| | What the rider sees |
|---|---|
| **One-time setup** | Vehicle (petrol bike / electric / bicycle), running cost per km (pre-filled, e.g. ₹2.5/km), and a daily net goal |
| **"Worth it?" badge** | Every upcoming job shows **Good / OK / Low** with net ₹/km, e.g. `₹75 → ₹67 net · Low · ₹20/km` |
| **Live preview while adding a job** | *"You'll keep ₹105 after ₹15 fuel · Low · ₹18/km"*, so the rider can judge a job before accepting it |
| **Daily goal ring** | On My tasks: *₹170 of ₹1,000 · about 4 more jobs like your average* |
| **Payouts breakdown** | Gross − Fuel = **You kept**, net ₹/km per platform, and a tip such as *"Zomato paid you 29% more per km than Zepto"* |

**How "Worth it?" is decided:** net = payout − distance × cost per km. Each job's net ₹/km is compared with **the rider's own average** from finished jobs (≥ average → Good, ≥ 70% → OK, below that or losing money → Low). Until the rider has finished some jobs, a ₹15/km baseline is used. All of this lives in one pure, unit-tested domain class, `EarningsReport`.

**What we'd measure:** how many riders set a daily goal and return to the Payouts tab, how often riders skip jobs marked Low, and whether net ₹/km goes up week over week.

<p>
  <img src="docs/screenshots/02-my-tasks.png" width="200" alt="Set-up prompt">
  <img src="docs/screenshots/03-real-earnings-setup.png" width="200" alt="Real Earnings settings">
</p>

---

## Assignment requirements

| Requirement | Implementation |
|---|---|
| Registration & login (email/password) | Firebase Auth: sign up, log in, forgot password, log out |
| Clear errors for invalid credentials | Firebase error codes mapped to plain messages (`AuthErrorMessages`), shown under the form; field validation |
| Create / edit / delete / view tasks | Job editor for create and edit; swipe left to delete, with **Undo** |
| Task fields | `title`, `description`, `dueDate`, `priority` (low / medium / high), plus gig fields `platform`, `payout`, `distanceKm`, `rating` |
| Backend storage | Cloud Firestore at `users/{uid}/tasks/{taskId}`, locked to each user by `firestore.rules` |
| Local data storage | Firestore offline persistence: loads instantly, works offline, syncs when back online |
| Mark complete / incomplete | Tap the circle on a job (optimistic update with rollback on failure) |
| Filter by priority & status | Filter chips: **To do / Done / All**, High / Medium / Low, plus platform and "Nearest first" |
| Sorted by due date | Earliest first, grouped into Earlier · Today · Tomorrow · This week · Later |
| Clean, responsive Material UI | Material 3, blue & white theme with illustrations, based on the reference screens; works on phones and tablets |

### Other gig-worker features
- **Platforms:** tag each job as Blinkit, Zepto, Swiggy, Zomato or Other, and filter by them.
- **Nearest first:** sort upcoming jobs by distance.
- **Four tabs:** **Upcoming**, **Done** (history by day), **Payouts** (weekly chart, split by platform, recent payouts) and **Ratings** (rate finished jobs 1–5★, average and per-platform scores).
- **Sample jobs:** a new account can load example jobs with one tap to explore the app.

---

## Architecture

Each feature has three layers, and dependencies only point inward: **presentation → domain ← data**.

```
lib/
├── main.dart                     # Firebase init, Firestore persistence, DI
├── app.dart                      # MaterialApp; AuthBloc drives top-level navigation
├── injection_container.dart      # get_it service locator
├── core/                         # errors, UseCase contract, theme, utils, shared widgets
└── features/
    ├── auth/                     # sign up / log in / reset password
    │   ├── domain/  data/  presentation/
    ├── tasks/                    # jobs, filters, tabs, stats
    │   ├── domain/               # Task, TaskFilter, GigStats, use cases, validation
    │   ├── data/                 # TaskModel, FirestoreTaskDataSource, repository
    │   └── presentation/         # TaskListBloc, TaskEditorCubit, pages, widgets
    └── earnings/                 # ⭐ Real Earnings
        ├── domain/               # EarningsProfile, EarningsReport (pure maths), use cases
        ├── data/                 # Firestore data source, model, repository
        └── presentation/         # EarningsProfileCubit, setup sheet, goal ring, badges
```

- **Domain** is pure Dart: entities, repository interfaces, use cases and business rules (`TaskFilter`, `GigStats`, `EarningsReport`, validation).
- **Data** talks to Firebase. Data sources throw typed exceptions; repositories convert them to `Either<Failure, T>` (fpdart), so the UI never sees Firebase types.
- **Presentation** has BLoCs and Cubits that depend only on use cases.

| Bloc / Cubit | Responsibility |
|---|---|
| `AuthBloc` | App-wide session; replaces the navigation stack on sign in / sign out |
| `AuthFormCubit` | Login / register / reset-password forms |
| `TaskListBloc` | Live job stream, filters and search, optimistic toggle / rating / delete + undo |
| `TaskEditorCubit` | Saving the create / edit form |
| `EarningsProfileCubit` | Live Real Earnings settings; optimistic save with rollback |

---

## Getting started

**Prerequisites:** Flutter 3.27+ (Dart 3.6+), a Firebase project, and the FlutterFire CLI (`dart pub global activate flutterfire_cli`).

```bash
flutter pub get
flutterfire configure            # point the app at your own Firebase project
```

In the Firebase console:
1. **Authentication → Sign-in method →** enable **Email/Password**.
2. **Firestore Database →** create a database.
3. Publish the security rules: `firebase deploy --only firestore:rules`.

Then run the app:

```bash
flutter run                      # phone, emulator or Chrome
flutter build apk --release      # Android APK
```

### Tests
```bash
flutter test                     # 49 tests
```
The tests cover:
- `EarningsReport`: net, worth-it classification, daily goal, platform comparison
- `EarningsProfileCubit` and settings validation
- `TaskFilter` sorting and filtering, and `GigStats`
- Use cases and `TaskListBloc`: optimistic updates with rollback, delete + undo, rating, sample jobs
- `AuthFormCubit` error messages
- `TaskTile` widget: tap, toggle, swipe to delete

---

## Design decisions
- **Firestore as both backend and local store.** Its cache gives offline-first behaviour without a second database to keep in sync.
- **Optimistic updates.** Completing, rating and deleting update the UI at once, and are rolled back with an error message if the backend rejects them.
- **Per-user data isolation.** Jobs and settings live under `users/{uid}/…`, and the rules let only the owner read or write them, with field validation.
- **Business logic in the domain layer.** Filtering, stats and earnings maths are pure and unit-tested; widgets only display the results.
- **Judging jobs against the rider's own average** rather than a fixed number, because pay varies a lot by city and platform.

## Next steps
- Live fuel prices by city, and GPS-measured distance
- A "time taken" field to show earnings per hour
- Tracking missing payouts and incentives, to support disputes
- Reminders before due jobs, and a dark theme
