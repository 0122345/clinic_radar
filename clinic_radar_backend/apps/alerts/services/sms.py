import logging

from django.conf import settings

logger = logging.getLogger("radar.sms")


def send_sms(phone, text):
    backend = settings.RADAR["SMS_BACKEND"]
    if backend == "console":
        logger.info("SMS to %s: %s", phone, text)
        return True
    # Plug a paid gateway (e.g. Africa's Talking) in here once the budget is approved.
    logger.warning("SMS backend %s is not configured", backend)
    return False
