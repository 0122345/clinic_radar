from datetime import date

from ..models import Forecast


def batch_outlook(batch, today=None):
    today = today or date.today()
    days = max((batch.expires_on - today).days, 0)
    forecast = Forecast.objects.filter(facility=batch.facility, medicine=batch.medicine).first()
    if not forecast or not forecast.daily_use:
        return {"days_to_expiry": days, "will_use": None, "at_risk": 0}
    will_use = min(batch.quantity, round(forecast.daily_use * days))
    return {"days_to_expiry": days, "will_use": will_use, "at_risk": batch.quantity - will_use}
