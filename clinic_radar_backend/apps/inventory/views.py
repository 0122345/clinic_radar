from django.db import transaction
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.parsers import MultiPartParser
from rest_framework.response import Response

from apps.accounts.permissions import IsAdmin, IsDistrictReader, IsStaff, IsStoreManager
from apps.alerts.services.notify import after_batch, after_count
from apps.audit.services import log_action

from .models import Batch, Facility, Forecast, Medicine, StockCount
from .serializers import (
    BatchSerializer, CheckSerializer, FacilitySerializer,
    ForecastSerializer, MedicineSerializer, StockCountSerializer,
)
from .services import forecast
from .services.checks import consistency_warnings
from .services.expiry import batch_outlook
from .services.importer import import_counts


class FacilityViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = FacilitySerializer
    permission_classes = [IsStaff]

    def get_queryset(self):
        return Facility.objects.filter(district=self.request.user.district)


class MedicineViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Medicine.objects.all()
    serializer_class = MedicineSerializer
    permission_classes = [IsStaff]


class StockCountViewSet(mixins.CreateModelMixin, mixins.ListModelMixin, viewsets.GenericViewSet):
    serializer_class = StockCountSerializer
    permission_classes = [IsStoreManager]

    def get_queryset(self):
        return StockCount.objects.filter(facility=self.request.user.facility).order_by("-counted_on")

    def create(self, request, *args, **kwargs):
        existing = StockCount.objects.filter(client_id=request.data.get("client_id")).first()
        if existing:
            return Response(self.get_serializer(existing).data, status=status.HTTP_200_OK)
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        warnings = consistency_warnings(
            request.user.facility, data["medicine"], data["on_hand"], data.get("received", 0),
        )
        confirmed = data.pop("confirmed")
        if warnings and not confirmed:
            return Response({"warnings": warnings}, status=status.HTTP_409_CONFLICT)
        with transaction.atomic():
            count = serializer.save(facility=request.user.facility, created_by=request.user)
            log_action(request.user, "count.create", count, warnings=warnings)
            result = forecast.refresh(count.facility, count.medicine)
        after_count(result)
        return Response(self.get_serializer(count).data, status=status.HTTP_201_CREATED)

    @action(detail=False, methods=["post"])
    def check(self, request):
        serializer = CheckSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        warnings = consistency_warnings(
            request.user.facility, data["medicine"], data["on_hand"], data.get("received", 0),
        )
        return Response({"warnings": warnings})

    @action(detail=False, methods=["post"], permission_classes=[IsAdmin], parser_classes=[MultiPartParser])
    def upload(self, request):
        file = request.FILES.get("file")
        if not file:
            return Response({"detail": "Attach a CSV file named 'file'."}, status=400)
        result = import_counts(file, request.user)
        log_action(request.user, "count.import", request.user, **result)
        return Response(result)


class BatchViewSet(viewsets.ModelViewSet):
    serializer_class = BatchSerializer
    permission_classes = [IsStoreManager]

    def get_queryset(self):
        return Batch.objects.filter(facility=self.request.user.facility, quantity__gt=0)

    def perform_create(self, serializer):
        batch = serializer.save(facility=self.request.user.facility)
        log_action(self.request.user, "batch.create", batch)
        after_batch(batch, batch_outlook(batch))


class ForecastViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = ForecastSerializer

    def get_permissions(self):
        return [IsStaff()] if self.action == "mine" else [IsDistrictReader()]

    def get_queryset(self):
        params = self.request.query_params
        queryset = Forecast.objects.select_related("facility", "medicine").filter(
            facility__district=self.request.user.district,
        )
        if params.get("medicine"):
            queryset = queryset.filter(medicine_id=params["medicine"])
        if params.get("facility"):
            queryset = queryset.filter(facility_id=params["facility"])
        return queryset.order_by("on_hand", "low_date", "days_left")

    @action(detail=False)
    def mine(self, request):
        queryset = Forecast.objects.filter(facility=request.user.facility).select_related("medicine")
        return Response(self.get_serializer(queryset, many=True).data)
