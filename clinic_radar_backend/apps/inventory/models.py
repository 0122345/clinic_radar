import uuid

from django.conf import settings
from django.db import models


class Facility(models.Model):
    class Kind(models.TextChoices):
        HEALTH_CENTRE = "health_centre", "Health centre"
        HOSPITAL = "hospital", "District hospital"

    code = models.CharField(max_length=20, unique=True)
    name = models.CharField(max_length=120)
    kind = models.CharField(max_length=20, choices=Kind.choices, default=Kind.HEALTH_CENTRE)
    district = models.CharField(max_length=80, db_index=True)
    sector = models.CharField(max_length=80)
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)
    phone = models.CharField(max_length=20, blank=True)
    closes_at = models.TimeField(null=True, blank=True)
    next_delivery = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ["name"]
        verbose_name_plural = "facilities"

    def __str__(self):
        return self.name


class Medicine(models.Model):
    code = models.CharField(max_length=20, unique=True)
    name = models.CharField(max_length=120)
    strength = models.CharField(max_length=40, blank=True)
    form = models.CharField(max_length=40)
    unit = models.CharField(max_length=20, default="units")
    note = models.CharField(max_length=120, blank=True)
    hospital_only = models.BooleanField(default=False)

    class Meta:
        ordering = ["name", "strength"]

    @property
    def label(self):
        return f"{self.name} {self.strength}".strip()

    def __str__(self):
        return self.label


class StockCount(models.Model):
    client_id = models.UUIDField(default=uuid.uuid4, unique=True)
    facility = models.ForeignKey(Facility, on_delete=models.CASCADE, related_name="counts")
    medicine = models.ForeignKey(Medicine, on_delete=models.PROTECT, related_name="counts")
    counted_on = models.DateField()
    on_hand = models.PositiveIntegerField()
    received = models.PositiveIntegerField(default=0)
    lost = models.PositiveIntegerField(default=0)
    note = models.CharField(max_length=240, blank=True)
    source = models.CharField(max_length=10, default="app")
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, on_delete=models.SET_NULL)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["counted_on", "created_at"]
        indexes = [models.Index(fields=["facility", "medicine", "counted_on"])]

    def __str__(self):
        return f"{self.facility} · {self.medicine} · {self.counted_on}"


class Batch(models.Model):
    facility = models.ForeignKey(Facility, on_delete=models.CASCADE, related_name="batches")
    medicine = models.ForeignKey(Medicine, on_delete=models.PROTECT, related_name="batches")
    batch_no = models.CharField(max_length=40)
    quantity = models.PositiveIntegerField()
    expires_on = models.DateField()

    class Meta:
        ordering = ["expires_on"]
        verbose_name_plural = "batches"

    def __str__(self):
        return f"{self.batch_no} ({self.medicine})"


class Forecast(models.Model):
    facility = models.ForeignKey(Facility, on_delete=models.CASCADE, related_name="forecasts")
    medicine = models.ForeignKey(Medicine, on_delete=models.CASCADE, related_name="forecasts")
    on_hand = models.PositiveIntegerField(default=0)
    counted_on = models.DateField(null=True)
    daily_use = models.FloatField(null=True)
    days_left = models.FloatField(null=True)
    low_date = models.DateField(null=True)
    high_date = models.DateField(null=True)
    low_confidence = models.BooleanField(default=False)
    enough_data = models.BooleanField(default=False)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        unique_together = [("facility", "medicine")]
        ordering = ["days_left"]

    @property
    def risk(self):
        if self.on_hand == 0:
            return "out"
        delivery = self.facility.next_delivery
        if self.low_date and delivery and self.low_date < delivery:
            return "before_delivery"
        return "healthy"
