from rest_framework import serializers

from .models import Batch, Facility, Forecast, Medicine, StockCount
from .services.expiry import batch_outlook


class FacilitySerializer(serializers.ModelSerializer):
    class Meta:
        model = Facility
        fields = [
            "id", "code", "name", "kind", "district", "sector",
            "latitude", "longitude", "phone", "closes_at", "next_delivery",
        ]


class MedicineSerializer(serializers.ModelSerializer):
    label = serializers.CharField(read_only=True)

    class Meta:
        model = Medicine
        fields = ["id", "code", "name", "strength", "form", "unit", "note", "hospital_only", "label"]


class StockCountSerializer(serializers.ModelSerializer):
    confirmed = serializers.BooleanField(write_only=True, default=False)
    client_id = serializers.UUIDField(validators=[])

    class Meta:
        model = StockCount
        fields = [
            "id", "client_id", "facility", "medicine", "counted_on",
            "on_hand", "received", "lost", "note", "confirmed", "created_at",
        ]
        read_only_fields = ["id", "facility", "created_at"]


class CheckSerializer(serializers.Serializer):
    medicine = serializers.PrimaryKeyRelatedField(queryset=Medicine.objects.all())
    on_hand = serializers.IntegerField(min_value=0)
    received = serializers.IntegerField(min_value=0, default=0)


class BatchSerializer(serializers.ModelSerializer):
    medicine_label = serializers.CharField(source="medicine.label", read_only=True)
    outlook = serializers.SerializerMethodField()

    class Meta:
        model = Batch
        fields = ["id", "medicine", "medicine_label", "batch_no", "quantity", "expires_on", "outlook"]

    def get_outlook(self, batch):
        return batch_outlook(batch)


class ForecastSerializer(serializers.ModelSerializer):
    facility_name = serializers.CharField(source="facility.name", read_only=True)
    medicine_label = serializers.CharField(source="medicine.label", read_only=True)
    risk = serializers.CharField(read_only=True)

    class Meta:
        model = Forecast
        fields = [
            "id", "facility", "facility_name", "medicine", "medicine_label", "on_hand",
            "counted_on", "daily_use", "days_left", "low_date", "high_date",
            "low_confidence", "enough_data", "risk",
        ]
