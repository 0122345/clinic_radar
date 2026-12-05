import random
from datetime import date, time, timedelta

from django.core.management.base import BaseCommand
from django.db import transaction

from apps.accounts.models import Role, User
from apps.inventory.models import Batch, Facility, Medicine, StockCount
from apps.inventory.services import forecast
from apps.public.models import PublicSettings

DISTRICT = "Gasabo"
FACILITIES = [
    ("GSB-KIM", "Kimironko Health Centre", "Kimironko", -1.9497, 30.1265),
    ("GSB-REM", "Remera Health Centre", "Remera", -1.9578, 30.1127),
    ("GSB-KIB", "Kibagabaga Hospital", "Kimironko", -1.9311, 30.1180),
    ("GSB-KAC", "Kacyiru Health Centre", "Kacyiru", -1.9398, 30.0889),
    ("GSB-GIS", "Gisozi Health Centre", "Gisozi", -1.9190, 30.0610),
    ("GSB-JAB", "Jabana Health Centre", "Jabana", -1.8930, 30.0490),
]
MEDICINES = [
    ("AMOX250", "Amoxicillin", "250 mg", "Capsules", "caps", "Antibiotic", 470),
    ("AMOX125", "Amoxicillin", "125 mg / 5 ml", "Syrup", "bottles", "Syrup for children", 60),
    ("COART", "Coartem", "20/120", "Tablets", "tabs", "Antimalarial", 260),
    ("ORSZ", "ORS + Zinc", "co-pack", "Co-pack", "packs", "Diarrhoea", 45),
    ("METF500", "Metformin", "500 mg", "Tablets", "tabs", "Diabetes", 300),
    ("PARA500", "Paracetamol", "500 mg", "Tablets", "tabs", "Pain and fever", 900),
    ("INSUL", "Insulin", "100 IU/ml", "Vial", "vials", "Diabetes", 20),
]
USERS = [
    ("+250785550142", "Jean", "Niyonzima", Role.STORE_MANAGER, "GSB-KIM"),
    ("+250785550143", "Aline", "Uwase", Role.STORE_MANAGER, "GSB-REM"),
    ("+250788000001", "Grace", "Mukamana", Role.PHARMACIST, None),
    ("+250788000002", "Eric", "Habimana", Role.HEALTH_OFFICER, None),
    ("+250788000003", "Admin", "Radar", Role.ADMIN, None),
]
PIN = "123456"


class Command(BaseCommand):
    help = "Load demo facilities, medicines, users and six months of counts."

    @transaction.atomic
    def handle(self, *args, **options):
        rng = random.Random(42)
        today = date.today()
        facilities = {code: self.facility(code, name, sector, lat, lng, today)
                      for code, name, sector, lat, lng in FACILITIES}
        medicines = {row[0]: self.medicine(row) for row in MEDICINES}
        for phone, first, last, role, code in USERS:
            self.user(phone, first, last, role, facilities.get(code))
        for facility in facilities.values():
            for row in MEDICINES:
                self.history(rng, facility, medicines[row[0]], row[-1], today)
        self.batches(facilities, medicines, today)
        settings, _ = PublicSettings.objects.get_or_create(district=DISTRICT)
        settings.enabled = True
        settings.save()
        self.stdout.write(self.style.SUCCESS(f"Seeded {DISTRICT}. Staff PIN is {PIN}."))

    def facility(self, code, name, sector, lat, lng, today):
        kind = "hospital" if "Hospital" in name else "health_centre"
        found, _ = Facility.objects.update_or_create(code=code, defaults={
            "name": name, "kind": kind, "district": DISTRICT, "sector": sector,
            "latitude": lat, "longitude": lng, "phone": "+250788123456",
            "closes_at": time(17, 0), "next_delivery": today + timedelta(days=14),
        })
        return found

    def medicine(self, row):
        code, name, strength, form, unit, note, _ = row
        found, _ = Medicine.objects.update_or_create(code=code, defaults={
            "name": name, "strength": strength, "form": form, "unit": unit, "note": note,
        })
        return found

    def user(self, phone, first, last, role, facility):
        user, _ = User.objects.update_or_create(phone=phone, defaults={
            "username": phone, "first_name": first, "last_name": last, "role": role,
            "district": DISTRICT, "facility": facility,
            "is_staff": role == Role.ADMIN, "is_superuser": role == Role.ADMIN,
        })
        user.set_password(PIN)
        user.save()

    def history(self, rng, facility, medicine, monthly, today):
        StockCount.objects.filter(facility=facility, medicine=medicine, source="seed").delete()
        stock = monthly * rng.uniform(1.2, 2.5)
        for month in range(6, -1, -1):
            counted = today - timedelta(days=30 * month + 2)
            received = round(monthly * rng.uniform(0.6, 1.3)) if month % 2 == 0 else 0
            stock = max(stock + received - monthly * rng.uniform(0.8, 1.2), 0)
            StockCount.objects.create(
                facility=facility, medicine=medicine, counted_on=counted, source="seed",
                on_hand=round(stock), received=received, lost=0,
            )
        forecast.refresh(facility, medicine, today)

    def batches(self, facilities, medicines, today):
        Batch.objects.filter(batch_no__startswith="DEMO-").delete()
        kim = facilities["GSB-KIM"]
        Batch.objects.create(facility=kim, medicine=medicines["ORSZ"], batch_no="DEMO-OZ2311",
                             quantity=200, expires_on=today + timedelta(days=58))
        Batch.objects.create(facility=kim, medicine=medicines["PARA500"], batch_no="DEMO-PC0921",
                             quantity=1000, expires_on=today + timedelta(days=87))
        Batch.objects.create(facility=facilities["GSB-REM"], medicine=medicines["AMOX250"],
                             batch_no="DEMO-A23118", quantity=400, expires_on=today + timedelta(days=80))
