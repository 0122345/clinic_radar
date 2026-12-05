from django.conf import settings
from rest_framework import serializers

from apps.alerts.models import Subscription
from apps.inventory.models import Facility

from .models import PublicSettings


class PublicSettingsSerializer(serializers.ModelSerializer):
    approved_by_name = serializers.CharField(source="approved_by.get_full_name", default=None, read_only=True)

    class Meta:
        model = PublicSettings
        fields = [
            "district", "enabled", "low_threshold_days", "hide_after_days",
            "medicines", "approved_by_name", "enabled_at",
        ]
        read_only_fields = ["district", "enabled_at"]


class SubscriptionSerializer(serializers.ModelSerializer):
    phone = serializers.RegexField(r"^\+?\d{9,15}$")
    facilities = serializers.PrimaryKeyRelatedField(queryset=Facility.objects.all(), many=True)
    consent = serializers.BooleanField(write_only=True)

    class Meta:
        model = Subscription
        fields = ["id", "phone", "medicine", "facilities", "channel", "early_warning", "consent", "consent_text"]

    def validate_consent(self, value):
        if not value:
            raise serializers.ValidationError("Consent is required to subscribe.")
        return value

    def validate(self, attrs):
        limit = settings.RADAR["MAX_SUBSCRIPTIONS"]
        if Subscription.objects.filter(phone=attrs["phone"]).count() >= limit:
            raise serializers.ValidationError(f"Up to {limit} medicines per phone number.")
        attrs.pop("consent")
        return attrs
