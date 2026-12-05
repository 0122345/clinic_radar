# Clinic Radar · backend

Django + Django REST Framework + PostgreSQL API for the Clinic Stock-out Radar app.

## Setup

```bash
python -m venv .venv
.venv\Scripts\activate            # source .venv/bin/activate on Linux/macOS
pip install -r requirements.txt
copy .env.example .env            # then set POSTGRES_PASSWORD and the secrets
createdb -U postgres clinic_radar
python manage.py migrate
python manage.py seed_demo        # Gasabo demo data, staff PIN 123456
python manage.py runserver 0.0.0.0:8000
```

Run the tests (in-memory SQLite, no Postgres needed):

```bash
python manage.py test --settings=config.settings_test
```

## Apps

| App | Owns |
| --- | --- |
| `accounts` | Staff users, roles, PIN login, SMS code for district roles |
| `inventory` | Facilities, medicines, monthly counts, batches, forecasts, CSV import |
| `transfers` | Transfer proposals that pass every rule, approve / reject / receive |
| `alerts` | In-app + SMS alerts, patient subscriptions, inbound SMS keywords |
| `public` | District switch for the public view and status-only endpoints |
| `reports` | Staff home, district summary, count status, monthly report (JSON/CSV) |
| `audit` | Append-only log of every count, edit, approval and export |

## Main endpoints (`/api/`)

| Method | Path | Who |
| --- | --- | --- |
| POST | `auth/login/`, `auth/verify/` | Staff |
| GET/POST | `counts/` (POST returns 409 with `warnings` until `confirmed`) | Store manager |
| POST | `counts/check/`, `counts/upload/` (CSV) | Store manager, admin |
| GET | `forecasts/`, `forecasts/mine/` | District, store manager |
| GET/POST | `batches/` | Store manager |
| POST | `transfers/generate/`, `transfers/{id}/approve/`, `reject/`, `receive/` | Pharmacist, receiver |
| GET | `alerts/`, POST `alerts/{id}/dismiss/` | Staff |
| GET | `public/medicines/?q=`, `public/medicines/{id}/availability/`, `public/facilities/{id}/` | Anyone |
| POST | `public/subscriptions/` (needs `consent: true`) | Anyone |
| GET/PATCH | `public/settings/` | District (pharmacist edits) |
| GET | `reports/staff-home/`, `reports/district/`, `reports/count-status/`, `reports/monthly/?export=csv` | Staff |
| POST | `sms/inbound/` (header `X-Webhook-Token`) | SMS gateway |

CSV import columns: `facility_code, medicine_code, counted_on, on_hand, received, lost`.

## Forecast

Date-aware weighted moving average (α = 0.4, longer periods weigh more), periods that
ended at zero are dropped, range from the 25th–75th percentile of the last 6 rates,
and "not enough data" below 3 usable periods.
