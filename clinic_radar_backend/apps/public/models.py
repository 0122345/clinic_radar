from django.conf import settings
from django.db import models


class PublicSettings(models.Model):
    district = models.CharField(max_length=80, unique=True)
    enabled = models.BooleanField(default=False)
    low_threshold_days = models.PositiveIntegerField(default=14)
    hide_after_days = models.PositiveIntegerField(default=45)
    medicines = models.ManyToManyField("inventory.Medicine", blank=True)
    approved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL,
    )
    enabled_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        verbose_name_plural = "public settings"

    def __str__(self):
        return f"Public view · {self.district}"
