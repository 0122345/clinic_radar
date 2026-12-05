from ..models import Forecast, StockCount

SPIKE_FACTOR = 3


def consistency_warnings(facility, medicine, on_hand, received):
    previous = (
        StockCount.objects.filter(facility=facility, medicine=medicine)
        .order_by("-counted_on", "-created_at")
        .first()
    )
    forecast = Forecast.objects.filter(facility=facility, medicine=medicine).first()
    warnings = []
    if previous and on_hand > previous.on_hand and received == 0:
        warnings.append({
            "code": "rose_without_delivery",
            "previous": previous.on_hand,
            "difference": on_hand - previous.on_hand,
        })
    monthly = forecast.daily_use * 30 if forecast and forecast.daily_use else None
    if monthly and on_hand > SPIKE_FACTOR * monthly:
        warnings.append({"code": "above_usual", "usual_monthly_use": round(monthly)})
    return warnings
