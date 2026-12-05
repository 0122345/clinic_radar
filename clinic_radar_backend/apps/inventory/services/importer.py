import csv
import io
from datetime import date

from django.db import transaction

from ..models import Facility, Medicine, StockCount
from . import forecast

COLUMNS = ["facility_code", "medicine_code", "counted_on", "on_hand", "received", "lost"]


def parse_row(row, facilities, medicines):
    facility = facilities.get(row.get("facility_code", "").strip())
    medicine = medicines.get(row.get("medicine_code", "").strip())
    if not facility:
        raise ValueError("unknown facility_code")
    if not medicine:
        raise ValueError("unknown medicine_code")
    numbers = [int(row.get(key) or 0) for key in ("on_hand", "received", "lost")]
    if min(numbers) < 0:
        raise ValueError("quantities cannot be negative")
    counted = date.fromisoformat(row["counted_on"].strip())
    on_hand, received, lost = numbers
    return StockCount(
        facility=facility, medicine=medicine, counted_on=counted,
        on_hand=on_hand, received=received, lost=lost, source="csv",
    )


def import_counts(file, user):
    reader = csv.DictReader(io.StringIO(file.read().decode("utf-8-sig")))
    missing = [c for c in COLUMNS if c not in (reader.fieldnames or [])]
    if missing:
        return {"imported": 0, "errors": [{"line": 1, "error": f"missing columns: {missing}"}]}
    facilities = {f.code: f for f in Facility.objects.all()}
    medicines = {m.code: m for m in Medicine.objects.all()}
    rows, errors = [], []
    for line, row in enumerate(reader, start=2):
        try:
            rows.append(parse_row(row, facilities, medicines))
        except (ValueError, KeyError, AttributeError) as exc:
            errors.append({"line": line, "error": str(exc)})
    for row in rows:
        row.created_by = user
    with transaction.atomic():
        StockCount.objects.bulk_create(rows)
        for pair in {(r.facility, r.medicine) for r in rows}:
            forecast.refresh(*pair)
    return {"imported": len(rows), "errors": errors}
