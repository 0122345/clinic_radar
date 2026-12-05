from django.conf import settings
from django.db import models

CONSENT_TEXT = (
    "I agree to get SMS about this medicine. We keep only your phone number, "
    "the medicine and the centres you chose. Text STOP to delete it within 24 hours."
)


class Alert(models.Model):
    class Kind(models.TextChoices):
        RUNS_OUT = "runs_out", "Runs out before delivery"
        OUT = "out", "Out of stock"
        EXPIRY = "expiry", "Expires before use"
        TRANSFER = "transfer", "Transfer update"

    kind = models.CharField(max_length=20, choices=Kind.choices)
    facility = models.ForeignKey("inventory.Facility", on_delete=models.CASCADE, related_name="alerts")
    medicine = models.ForeignKey("inventory.Medicine", on_delete=models.CASCADE, related_name="alerts")
    message = models.CharField(max_length=240)
    sent_to = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, on_delete=models.SET_NULL, related_name="alerts",
    )
    sent_at = models.DateTimeField(auto_now_add=True)
    read = models.BooleanField(default=False)
    dismissed_reason = models.CharField(max_length=240, blank=True)

    class Meta:
        ordering = ["-sent_at"]

    def __str__(self):
        return f"{self.get_kind_display()} · {self.facility} · {self.medicine}"


class Subscription(models.Model):
    class Channel(models.TextChoices):
        APP = "push", "App notification"
        SMS = "sms", "SMS"

    phone = models.CharField(max_length=20, db_index=True)
    medicine = models.ForeignKey("inventory.Medicine", on_delete=models.CASCADE)
    facilities = models.ManyToManyField("inventory.Facility")
    channel = models.CharField(max_length=10, choices=Channel.choices, default=Channel.SMS)
    early_warning = models.BooleanField(default=False)
    consent_text = models.TextField(default=CONSENT_TEXT)
    consented_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.phone} · {self.medicine}"
