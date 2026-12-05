from rest_framework import serializers

from .models import TransferProposal


class TransferSerializer(serializers.ModelSerializer):
    from_name = serializers.CharField(source="from_facility.name", read_only=True)
    to_name = serializers.CharField(source="to_facility.name", read_only=True)
    medicine_label = serializers.CharField(source="medicine.label", read_only=True)
    batch_no = serializers.CharField(source="batch.batch_no", default=None, read_only=True)
    batch_expiry = serializers.DateField(source="batch.expires_on", default=None, read_only=True)

    class Meta:
        model = TransferProposal
        fields = [
            "id", "from_facility", "from_name", "to_facility", "to_name", "medicine",
            "medicine_label", "batch_no", "batch_expiry", "quantity", "suggested_quantity",
            "distance_km", "reasons", "status", "reject_reason", "created_at",
            "decided_at", "received_at",
        ]
        read_only_fields = fields


class ApproveSerializer(serializers.Serializer):
    quantity = serializers.IntegerField(min_value=1, required=False)


class ReasonSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=240)
