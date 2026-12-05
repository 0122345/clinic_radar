from datetime import date
from math import asin, cos, radians, sin, sqrt

from .models import PublicSettings

AVAILABLE, LOW, OUT, STALE = "available", "low", "out", "no_recent_count"


def settings_for(district):
    found, _ = PublicSettings.objects.get_or_create(district=district)
    return found


def public_status(forecast, rules, today=None):
    today = today or date.today()
    if not forecast.counted_on or (today - forecast.counted_on).days > rules.hide_after_days:
        return STALE
    if forecast.on_hand == 0 or (forecast.days_left is not None and forecast.days_left <= 0):
        return OUT
    if forecast.risk == "before_delivery":
        return LOW
    if forecast.days_left is not None and forecast.days_left < rules.low_threshold_days:
        return LOW
    return AVAILABLE


def distance_km(lat1, lng1, lat2, lng2):
    lat1, lng1, lat2, lng2 = map(radians, map(float, (lat1, lng1, lat2, lng2)))
    a = sin((lat2 - lat1) / 2) ** 2 + cos(lat1) * cos(lat2) * sin((lng2 - lng1) / 2) ** 2
    return round(6371 * 2 * asin(sqrt(a)), 1)
