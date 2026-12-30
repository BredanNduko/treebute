# Tithe Easy (treebute)

A small Flutter app for working out what to give and keeping a record of it.

**Try it:** https://bredan-nduko.vercel.app/demo/tithe-easy/

- **Tithe** — enter your income and see the 10% tithe and what remains, as you type.
- **Budget** — the tithe comes off the top, then the rest is split 50 / 30 / 20 into needs,
  wants and savings.
- **Other** — record any other contribution.
- **History** — everything you save is kept on the device, with "given this month" and
  all-time tithe totals. Swipe to delete an entry.
- **WhatsApp** — add a Kenyan mobile number (07…, 01…, +254…) and the summary opens in WhatsApp,
  ready to send.
- **Settings** — choose your own tithe percentage (1–30%, in half-percent steps) and save a default
  WhatsApp number so it is pre-filled.
- **Charts and export** — a six-month "given per month" chart, undo after deleting, and
  "Copy as CSV" to paste your history into Excel or Google Sheets.

Runs on Android, iOS and the web.

## Run it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel).

```bash
# one-time: generate the platform folders (they are not committed)
flutter create . --platforms=web,android,ios --project-name treebute --org com.treebute

flutter pub get
flutter run -d chrome        # or: flutter run (phone/emulator)
```

## Test

```bash
flutter analyze
flutter test
```

`test/money_test.dart` covers the maths (tithe, budget split, amount parsing, phone
normalisation, money formatting). `test/widget_test.dart` drives the app: live tithe, budget split,
form validation, and saving to history.

## Project layout

```
lib/
  main.dart                 app, theme, bottom navigation
  logic/money.dart          pure calculation + formatting helpers
  models/                   Purpose, Contribution (JSON in/out)
  logic/export.dart         history → CSV
  services/history_store.dart   saved history (shared_preferences)
  services/settings_store.dart  tithe % and default number
  screens/home_screen.dart      calculator form + summary / WhatsApp
  screens/history_screen.dart   saved entries, totals, monthly chart
  screens/settings_screen.dart  preferences
test/
web/                        index.html + manifest for the web build
```

## Deploy the web app to Vercel

GitHub Actions (`.github/workflows/ci.yml`) analyzes, tests and builds the web app on every push.
On `main` it also deploys `build/web` to Vercel once you add these repository secrets
(GitHub → Settings → Secrets and variables → Actions):

| Secret | Where to get it |
|---|---|
| `VERCEL_TOKEN` | vercel.com → Account Settings → Tokens |
| `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` | optional; from `.vercel/project.json` after running `vercel link` once. Without them the first deploy creates a project named `treebute`. |

To deploy by hand instead: `flutter build web --release && npx vercel deploy build/web --prod`.
