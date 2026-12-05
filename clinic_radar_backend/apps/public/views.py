from django.db.models import Q
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import generics
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import PharmacistOrReadOnly
from apps.audit.services import log_action
from apps.inventory.models import Facility, Forecast, Medicine

from .models import PublicSettings
from .serializers import PublicSettingsSerializer, SubscriptionSerializer
from .services import distance_km, public_status


def visible_forecasts():
    live = PublicSettings.objects.filter(enabled=True).prefetch_related("medicines")
    rules, scope = {}, Q(pk__in=[])
    for district in live:
        rules[district.district] = district
        ids = [m.id for m in district.medicines.all()]
        rule = Q(facility__district=district.district)
        scope |= rule & Q(medicine_id__in=ids) if ids else rule
    shown = Forecast.objects.select_related("facility", "medicine").filter(scope)
    return shown, rules


def status_row(forecast, rules, lat=None, lng=None):
    facility = forecast.facility
    row = {
        "facility": facility.id,
        "facility_name": facility.name,
        "phone": facility.phone,
        "closes_at": facility.closes_at,
        "medicine": forecast.medicine_id,
        "medicine_label": forecast.medicine.label,
        "status": public_status(forecast, rules[facility.district]),
        "counted_on": forecast.counted_on,
    }
    if lat and lng:
        row["distance_km"] = distance_km(lat, lng, facility.latitude, facility.longitude)
    return row


class MedicineSearchView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        query = request.query_params.get("q", "").strip()
        shown, rules = visible_forecasts()
        medicines = Medicine.objects.filter(Q(name__icontains=query) | Q(code__iexact=query))[:20]
        results = []
        for medicine in medicines:
            rows = [status_row(f, rules) for f in shown.filter(medicine=medicine)]
            available = sum(r["status"] in ("available", "low") for r in rows)
            results.append({
                "id": medicine.id, "label": medicine.label, "form": medicine.form,
                "note": medicine.note, "hospital_only": medicine.hospital_only, "centres": available,
            })
        return Response(results)


class AvailabilityView(APIView):
    permission_classes = [AllowAny]

    def get(self, request, medicine_id):
        lat, lng = request.query_params.get("lat"), request.query_params.get("lng")
        shown, rules = visible_forecasts()
        rows = [status_row(f, rules, lat, lng) for f in shown.filter(medicine_id=medicine_id)]
        rows.sort(key=lambda r: (r.get("distance_km", 0), r["facility_name"]))
        return Response(rows)


class FacilityStatusView(APIView):
    permission_classes = [AllowAny]

    def get(self, request, facility_id):
        facility = get_object_or_404(Facility, pk=facility_id)
        shown, rules = visible_forecasts()
        rows = [status_row(f, rules) for f in shown.filter(facility=facility)]
        return Response({"id": facility.id, "name": facility.name, "phone": facility.phone,
                         "closes_at": facility.closes_at, "latitude": facility.latitude,
                         "longitude": facility.longitude, "medicines": rows})


class SubscribeView(generics.CreateAPIView):
    permission_classes = [AllowAny]
    serializer_class = SubscriptionSerializer


class PublicSettingsView(generics.RetrieveUpdateAPIView):
    serializer_class = PublicSettingsSerializer
    permission_classes = [PharmacistOrReadOnly]

    def get_object(self):
        found, _ = PublicSettings.objects.get_or_create(district=self.request.user.district)
        return found

    def perform_update(self, serializer):
        switched_on = serializer.validated_data.get("enabled") and not serializer.instance.enabled
        extra = {"approved_by": self.request.user, "enabled_at": timezone.now()} if switched_on else {}
        saved = serializer.save(**extra)
        log_action(self.request.user, "public.update", saved, enabled=saved.enabled)
