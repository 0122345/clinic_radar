from apps.inventory.models import Facility, Forecast, Medicine
from apps.public.services import public_status, settings_for

from ..models import Subscription

WORDS = {
    "available": "likely available",
    "low": "running low, call first",
    "out": "not available",
    "no_recent_count": "no recent count",
}
HELP = "Text a medicine and a centre, e.g. AMOX KIMIRONKO. Text STOP to unsubscribe."


def stop(phone):
    deleted, _ = Subscription.objects.filter(phone=phone).delete()
    return "You are unsubscribed. Your number is deleted." if deleted else "You had no subscriptions."


def lookup(medicine_word, facility_word):
    medicine = Medicine.objects.filter(name__istartswith=medicine_word).first()
    facility = Facility.objects.filter(name__istartswith=facility_word).first()
    if not medicine or not facility:
        return HELP
    rules = settings_for(facility.district)
    forecast = Forecast.objects.filter(medicine=medicine, facility=facility).first()
    if not rules.enabled or not forecast:
        return f"No public data for {facility.name} yet."
    status = WORDS[public_status(forecast, rules)]
    return f"{medicine.label} at {facility.name}: {status} (counted {forecast.counted_on:%d %b})."


def reply_to(phone, text):
    words = text.strip().upper().split()
    if words == ["STOP"]:
        return stop(phone)
    if len(words) == 2:
        return lookup(*words)
    return HELP
