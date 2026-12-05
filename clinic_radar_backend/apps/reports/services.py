from collections import Counter
from datetime import date, timedelta

from django.conf import settings

from apps.inventory.models import Facility, Forecast, Medicine, StockCount
from apps.inventory.services.forecast import periods, smooth
from apps.transfers.models import TransferProposal

ACCURACY_DAYS = 3


def month_bounds(month):
    start = date.fromisoformat(f"{month}-01")
    end = (start + timedelta(days=32)).replace(day=1)
    return start, end


def count_due(start):
    return (start + timedelta(days=32)).replace(day=settings.RADAR["COUNT_DUE_DAY"])


def count_status(district, start, end):
    total = Medicine.objects.count()
    rows = []
    for facility in Facility.objects.filter(district=district):
        counts = StockCount.objects.filter(facility=facility, counted_on__gte=start, counted_on__lt=end)
        done = counts.values("medicine").distinct().count()
        last = StockCount.objects.filter(facility=facility).order_by("-created_at").first()
        state = "counted" if done >= total else "in_progress" if done else "not_started"
        rows.append({
            "facility": facility.id, "name": facility.name, "phone": facility.phone,
            "counted": done, "total": total, "status": state,
            "last_sync": last and last.created_at,
        })
    return rows


def stockout_days(district, start, end):
    days = Counter()
    zeros = StockCount.objects.filter(
        facility__district=district, on_hand=0, counted_on__gte=start, counted_on__lt=end,
    ).select_related("medicine")
    for count in zeros:
        nxt = StockCount.objects.filter(
            facility=count.facility, medicine=count.medicine, counted_on__gt=count.counted_on,
        ).order_by("counted_on").first()
        stop = min(nxt.counted_on if nxt else end, end)
        days[count.medicine.name] += (stop - count.counted_on).days
    return days


def accuracy(district):
    hits = total = 0
    for forecast in Forecast.objects.filter(facility__district=district, enough_data=True):
        counts = list(StockCount.objects.filter(facility=forecast.facility, medicine=forecast.medicine))
        usable = [p for p in periods(counts[:-1]) if not p.hit_zero]
        if len(usable) < 3:
            continue
        use, prev, cur = smooth(usable), counts[-2], counts[-1]
        predicted = prev.on_hand + cur.received - cur.lost - use * (cur.counted_on - prev.counted_on).days
        total += 1
        hits += abs(predicted - cur.on_hand) / use <= ACCURACY_DAYS if use else 0
    return round(hits / total * 100) if total else None


def monthly(district, month):
    start, end = month_bounds(month)
    status = count_status(district, start, end)
    due = count_due(start)
    on_time = sum(
        1 for f in Facility.objects.filter(district=district)
        if StockCount.objects.filter(facility=f, counted_on__gte=start, created_at__date__lte=due).exists()
    )
    days = stockout_days(district, start, end)
    transfers = TransferProposal.objects.filter(
        to_facility__district=district, status="received", received_at__date__gte=start,
        received_at__date__lt=end,
    ).count()
    return {
        "month": month,
        "facilities": len(status),
        "stockout_days": sum(days.values()),
        "by_medicine": days.most_common(5),
        "on_time_percent": round(on_time / len(status) * 100) if status else None,
        "transfers_done": transfers,
        "forecast_accuracy_percent": accuracy(district),
    }
