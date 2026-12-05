from django.conf import settings
from django.db import models


class TransferProposal(models.Model):
    class Status(models.TextChoices):
        PROPOSED = "proposed", "Proposed"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        RECEIVED = "received", "Received"
        PROBLEM = "problem", "Problem reported"

    from_facility = models.ForeignKey(
        "inventory.Facility", on_delete=models.CASCADE, related_name="transfers_out",
    )
    to_facility = models.ForeignKey(
        "inventory.Facility", on_delete=models.CASCADE, related_name="transfers_in",
    )
    medicine = models.ForeignKey("inventory.Medicine", on_delete=models.PROTECT)
    batch = models.ForeignKey("inventory.Batch", null=True, blank=True, on_delete=models.SET_NULL)
    quantity = models.PositiveIntegerField()
    suggested_quantity = models.PositiveIntegerField()
    distance_km = models.FloatField()
    reasons = models.JSONField(default=list)
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.PROPOSED)
    approver = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL,
    )
    reject_reason = models.CharField(max_length=240, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    decided_at = models.DateTimeField(null=True, blank=True)
    received_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.quantity} {self.medicine} {self.from_facility} → {self.to_facility}"
