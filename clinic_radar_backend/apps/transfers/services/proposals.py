from datetime import date

from django.conf import settings

from apps.inventory.models import Batch, Forecast
from apps.public.services import distance_km

from ..models import TransferProposal

MIN_WEEKS = 1


def days_until(day, today):
    return max((day - today).days, 0) if day else 30


def need_of(receiver, today):
    to_delivery = days_until(receiver.facility.next_delivery, today)
    return round(receiver.daily_use * to_delivery - receiver.on_hand)


def spare_of(sender, today):
    safety = settings.RADAR["SAFETY_STOCK_DAYS"] * sender.daily_use
    own = days_until(sender.facility.next_delivery, today) * sender.daily_use
    return int(sender.on_hand - safety - own)


def first_batch(sender, receiver, quantity, today):
    batches = Batch.objects.filter(facility=sender.facility, medicine=sender.medicine, quantity__gt=0)
    days_to_use = (receiver.on_hand + quantity) / receiver.daily_use
    for batch in batches.order_by("expires_on"):
        if (batch.expires_on - today).days >= days_to_use:
            return batch
    return None


def evaluate(receiver, sender, today):
    km = distance_km(
        receiver.facility.latitude, receiver.facility.longitude,
        sender.facility.latitude, sender.facility.longitude,
    )
    need, spare = need_of(receiver, today), spare_of(sender, today)
    quantity = min(need, spare)
    if km > settings.RADAR["TRANSFER_MAX_KM"] or quantity < MIN_WEEKS * 7 * receiver.daily_use:
        return None
    batch = first_batch(sender, receiver, quantity, today)
    reasons = [
        f"{receiver.facility.name} runs out around {receiver.low_date:%d %b}, before its delivery",
        f"{sender.facility.name} keeps at least {settings.RADAR['SAFETY_STOCK_DAYS'] // 7} weeks of safety stock",
        f"Within {km} km of each other",
        f"Covers {receiver.facility.name} until its next delivery",
    ]
    if batch:
        reasons.append(f"Sends batch {batch.batch_no} expiring {batch.expires_on:%b %Y} first")
    return {"quantity": quantity, "distance_km": km, "batch": batch, "reasons": reasons}


def generate(district, today=None):
    today = today or date.today()
    usable = Forecast.objects.select_related("facility", "medicine").filter(
        facility__district=district, enough_data=True, daily_use__gt=0,
    )
    created = []
    for receiver in [f for f in usable if f.risk == "before_delivery"]:
        open_ones = TransferProposal.objects.filter(
            to_facility=receiver.facility, medicine=receiver.medicine, status="proposed",
        )
        if open_ones.exists():
            continue
        senders = usable.filter(medicine=receiver.medicine).exclude(facility=receiver.facility)
        options = [(s, evaluate(receiver, s, today)) for s in senders]
        options = sorted([o for o in options if o[1]], key=lambda o: o[1]["distance_km"])
        if options:
            sender, plan = options[0]
            created.append(TransferProposal.objects.create(
                from_facility=sender.facility, to_facility=receiver.facility,
                medicine=receiver.medicine, suggested_quantity=plan["quantity"], **plan,
            ))
    return created
