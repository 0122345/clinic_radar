# Clinic Radar · mobile app

Flutter app for Clinic Stock-out Radar: patients check "is it worth the trip?",
store managers record the monthly count offline, district pharmacists act on alerts
and transfer proposals.

## Run

```bash
flutter pub get
flutter run                                              # Android emulator → http://10.0.2.2:8000/api
flutter run --dart-define=API_BASE=http://192.168.1.10:8000/api   # real phone
```

When the server can't be reached, screens fall back to sample data. Demo staff sign-in
offline: `785550142` (store manager) or `788000001` (pharmacist), PIN `123456`.

## Structure

```
lib/
  core/       colours, theme, strings (rw/en/fr), config, formatting
  data/       models, api_client, local_store (shared_preferences), repositories, demo data
  provider/   ChangeNotifier state: settings, auth, search, watchlist, counts, staff, district
  widget/     neumorphic cards, buttons, fields, pills, glass nav bar, logo, radar ring
  screens/    patient/, staff/, district/ and the gate
```

Counts are saved to shared_preferences first, then sent every minute with a client id
so retries never create duplicates.
