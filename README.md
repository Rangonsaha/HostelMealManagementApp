# Meal Khata (Flutter)

Mobile client for the **HostelMealManagement API** (`C:\HostelMealManagement`, .NET 10). The API is the source of truth and is not changed by this app.

## Features

| Area | Members | Admins (extra) |
|---|---|---|
| Account | Register, log in with email or phone, stay logged in (60-min token, then "session expired"), edit profile, change password | |
| Hostels | Join with a code, create a hostel, switch between hostels, member list, leave a hostel | Member roles, activate or deactivate members, per-member fixed meal, hostel settings |
| Home | Personal monthly cost, deposits, due or advance, meal request, today and tomorrow's bookings, cost breakdown and payments | Hostel meals by day and type, monthly deposits, expenses and net balance. Shortcuts open daily meal entry and both money forms on the selected date |
| Meals | Request a meal (today or later), change quantity, cancel, see daily meals | Approvals tab with a quick approve button and a menu for other actions, daily entry for all members, generate fixed meals (±7 days) |
| Notifications | Own approved meals | Pending meal requests from all members |
| Money | See expenses, see own payments | Add, edit and delete expenses; record, edit and delete payments |
| Reports | My bill (meals, rate, food cost, shared cost, payable, paid, due or advance), expense, meal and payment summaries, month by month | Every member's bill and hostel totals |
| Joining codes | | Create (the code is shown **once**, with Copy), list with status, revoke |

## Run

Start the API first (local development API on `http://localhost:5076`), then:

| Target | Command |
|---|---|
| Android emulator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5076` |
| Android phone (same Wi-Fi) | `flutter run --dart-define=API_BASE_URL=http://<PC-LAN-IP>:5076` (the API must listen on that address) |
| Chrome | The API sends no CORS headers, so serve `build/web` behind a same-origin proxy that forwards `/api` and `/health`, and build with `--dart-define=API_BASE_URL=<proxy origin>` |

Without `API_BASE_URL`, the app uses `10.0.2.2:5076` on Android and `localhost:5076` elsewhere.
Plain `http://` is allowed in **debug** Android builds only (`android/app/src/debug/AndroidManifest.xml`); release builds need HTTPS.

Demo logins on the local manual-test database: `admin@test.local` and `member@test.local`.
Their password is kept out of the repo; pass it to the live tests with `--dart-define=LIVE_PASSWORD=...`.

## Release build

1. Create a keystore and `android/key.properties` (both are git-ignored):
   ```
   storeFile=C:/path/to/hostel-meal.jks
   storePassword=...
   keyAlias=hostel-meal
   keyPassword=...
   ```
   Without this file, release builds are signed with the debug key, which is fine for testing but not for the Play Store.
2. `flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-api-host>`

App id: `com.intuitive.hostel_meal`. The launcher icon is a vector adaptive icon (`res/mipmap-anydpi-v26`).

## Structure

```
lib/
  core/        api client (Dio + bearer token + problem+json → ApiException), token storage,
               DhakaClock (Asia/Dhaka "today"), JSON readers (numbers may arrive as strings),
               validators mirroring the API rules, YearMonth, formatting, theme, shared widgets
  features/
    auth/      login, register, splash/session restore, AuthController
    hostels/   list/switch, create, join, hostel shell (bottom tabs), members
    home/      dashboard
    meals/     requests, approvals, daily meals, request form
    money/     expenses, payments and their forms
    reports/   billing and monthly summaries
    admin/     member admin sheet, joining codes, fixed meals, hostel settings
    account/   profile, change password
    lookups/   meal types, expense categories
    common/    refreshAfterWrite (refetch lists and reports after any change)
  router.dart  go_router + pure authRedirect
```

State: Riverpod 3 with `ProviderScope(retry: null)`, so failures show Retry instead of auto-retrying.
Models are plain Dart classes with defensive `fromJson` (no code generation).

## Rules the app follows
- The token is kept in secure storage; the password is never stored. Tokens, passwords and joining codes are never logged.
- Roles are per hostel and always re-read from the API; the server still enforces every rule.
- "Today" is today in Asia/Dhaka, whatever the phone's time zone.
- A billing balance is `payable − paid`: positive means the member still owes, negative means they paid in advance.
- The daily count uses booked quantities, including fixed meals. Pending requests count only after approval. An admin's monthly net is deposits minus recorded expenses.
- Meal notifications are in-app. The active hostel checks for changes every 30 seconds in the foreground and on resume. Two API date ranges cover meal dates from 31 days ago through 90 days ahead. The bell remembers the last read event time on this device per user, hostel and role. There is no background push service.

## Tests

```
flutter analyze
flutter test                                                         # unit + widget tests
flutter test test/live --dart-define=LIVE_API=http://localhost:5076   # against a running local API (TEST DATABASE ONLY: it writes)
```
