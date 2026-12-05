from rest_framework import serializers

from .models import Alert


class AlertSerializer(serializers.ModelSerializer):
    facility_name = serializers.CharField(source="facility.name", read_only=True)
    medicine_label = serializers.CharField(source="medicine.label", read_only=True)

    class Meta:
        model = Alert
        fields = [
            "id", "kind", "facility", "facility_name", "medicine", "medicine_label",
            "message", "sent_at", "read", "dismissed_reason",
        ]
        read_only_fields = fields


class DismissSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=240)


class InboundSmsSerializer(serializers.Serializer):
    sender = serializers.CharField(max_length=20)
    text = serializers.CharField(max_length=160)
