from datetime import timedelta

from django.utils import timezone

from apps.accounts.models import Role, User

from ..models import Alert, Subscription
from .sms import send_sms

QUIET_DAYS = 7


def pharmacists(district):
    return User.objects.filter(role=Role.PHARMACIST, district=district, is_active=True)


def raise_alert(kind, facility, medicine, message):
    since = timezone.now() - timedelta(days=QUIET_DAYS)
    recent = Alert.objects.filter(kind=kind, facility=facility, medicine=medicine, sent_at__gte=since)
    if recent.exists():
        return []
    created = []
    for user in pharmacists(facility.district):
        created.append(Alert.objects.create(
            kind=kind, facility=facility, medicine=medicine, message=message, sent_to=user,
        ))
        send_sms(user.phone, f"Stock-out Radar: {message}")
    return created


def back_in_stock(forecast):
    counts = list(forecast.facility.counts.filter(medicine=forecast.medicine).order_by("-counted_on")[:2])
    if len(counts) < 2 or counts[1].on_hand > 0 or counts[0].on_hand == 0:
        return
    subscribers = Subscription.objects.filter(medicine=forecast.medicine, facilities=forecast.facility)
    for sub in subscribers:
        send_sms(sub.phone, f"{forecast.medicine.label} is back at {forecast.facility.name}.")


def after_count(forecast):
    label = f"{forecast.medicine.label} at {forecast.facility.name}"
    if forecast.risk == "out":
        raise_alert(Alert.Kind.OUT, forecast.facility, forecast.medicine, f"{label} is out of stock.")
    elif forecast.risk == "before_delivery":
        day = forecast.low_date.strftime("%d %b")
        message = f"{label} may run out around {day}, before the next delivery."
        raise_alert(Alert.Kind.RUNS_OUT, forecast.facility, forecast.medicine, message)
    back_in_stock(forecast)


def after_batch(batch, outlook):
    if outlook["at_risk"] <= 0:
        return
    message = f"{outlook['at_risk']} {batch.medicine.label} at {batch.facility.name} may expire unused."
    raise_alert(Alert.Kind.EXPIRY, batch.facility, batch.medicine, message)
