# SkyBox

Personal cloud lockers in the browser. You pick a free locker number, set a password, and keep your photos and documents there. Later you open it from any device with just the number and the password, with no email and no SMS codes.

**Live:** [skyboxcloud.uz](https://skyboxcloud.uz). It has around 50 real users so far.

## What it does

- **Lockers with their own password.** Each locker is a numbered box. Share the number and password with someone you trust and they can open it too.
- **Premium numbers.** Short and memorable numbers are sold separately. People buy them as gifts.
- **Storage plans** from 2 GB to 1 TB, paid with Payme or Click.
- **Files are encrypted on the client** (AES) before they go to storage, then decrypted when you download them.
- **Live locker status.** The list of free and taken lockers updates through Supabase Realtime, so two people can't grab the same number at once.
- **AI search inside files** (optional). Ask "find the photo of my passport" and Gemini looks through the images and documents in the locker.
- **Support chat**, order history, and a help page.
- Uzbek, Russian and English, light and dark theme.

## Stack

| | |
|---|---|
| App | Flutter web, BLoC / Cubit, go_router |
| Backend | Supabase: Postgres, Storage, Realtime, RPC functions |
| Payments | Payme, Click |
| AI | Gemini API |

## Project layout

```
lib/
  cubits/       state for lockers, files, orders, registration, plans, theme, language
  services/     Supabase API, upload/download with encryption, realtime, payments, AI
  models/       locker, file, order, storage plan, message
  ui/           landing page, locker page, lists, orders, support, AI chat
  l10n/         uz / ru / en translations
  config/       build-time settings (env.dart)
```

## Running it

```bash
flutter pub get
cp env.example.json env.json      # put your Gemini key here, or leave it empty
flutter run -d chrome --dart-define-from-file=env.json
```

Production build:

```bash
flutter build web --release --dart-define-from-file=env.json
```

Without a Gemini key the app works as usual. Only the AI chat answers that it isn't set up.

## Notes

- `env.json` is gitignored. Don't commit keys. Anything passed with `--dart-define` still ends up inside the web build, so the Gemini key should be restricted to the site's domain in Google Cloud, or moved behind a Supabase Edge Function.
- The Supabase URL and anon key in `lib/constants/constants.dart` are the public client keys. What each user can read or write is decided by the Row Level Security policies on the database, not by hiding that key.
