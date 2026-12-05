from dataclasses import dataclass
from datetime import date, timedelta
from statistics import quantiles

from ..models import Forecast, StockCount

ALPHA = 0.4
MIN_PERIODS = 3
SPREAD_WINDOW = 6


@dataclass(frozen=True)
class Period:
    days: int
    rate: float
    hit_zero: bool


def periods(counts):
    pairs = zip(counts, counts[1:])
    result = []
    for prev, cur in pairs:
        days = (cur.counted_on - prev.counted_on).days
        if days <= 0:
            continue
        used = prev.on_hand + cur.received - cur.lost - cur.on_hand
        result.append(Period(days, max(used, 0) / days, cur.on_hand == 0))
    return result


def smooth(usable):
    level = usable[0].rate
    for period in usable[1:]:
        # Longer periods carry more weight than short ones.
        alpha = 1 - (1 - ALPHA) ** (period.days / 30)
        level = alpha * period.rate + (1 - alpha) * level
    return level


def spread(usable):
    rates = [p.rate for p in usable[-SPREAD_WINDOW:]]
    if len(rates) < 2:
        return rates[0], rates[0]
    q1, _, q3 = quantiles(rates, n=4, method="inclusive")
    return q1, q3


def estimate(counts, today=None):
    today = today or date.today()
    last = counts[-1] if counts else None
    usable = [p for p in periods(counts) if not p.hit_zero]
    result = {"on_hand": last.on_hand if last else 0, "counted_on": last and last.counted_on}
    if len(usable) < MIN_PERIODS:
        return {**result, "enough_data": False}
    use = smooth(usable)
    since = (today - last.counted_on).days
    low_rate, high_rate = spread(usable)
    left = last.on_hand / use - since if use else 999
    soon = last.on_hand / high_rate - since if high_rate else left
    late = last.on_hand / low_rate - since if low_rate else left
    return {
        **result,
        "enough_data": True,
        "daily_use": round(use, 2),
        "days_left": round(max(left, 0), 1),
        "low_date": today + timedelta(days=max(soon, 0)),
        "high_date": today + timedelta(days=max(late, 0)),
        "low_confidence": (late - soon) > max(left, 7) * 0.5,
    }


def refresh(facility, medicine, today=None):
    counts = list(StockCount.objects.filter(facility=facility, medicine=medicine))
    values = estimate(counts, today)
    blank = {"daily_use": None, "days_left": None, "low_date": None, "high_date": None}
    forecast, _ = Forecast.objects.update_or_create(
        facility=facility,
        medicine=medicine,
        defaults={**blank, "low_confidence": False, **values},
    )
    return forecast
