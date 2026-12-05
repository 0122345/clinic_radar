import csv
from datetime import date, timedelta

from django.http import HttpResponse
from django.utils import timezone
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsDistrictReader, IsStoreManager
from apps.audit.services import log_action
from apps.inventory.models import Batch, Forecast, Medicine, StockCount
from apps.inventory.services.expiry import batch_outlook
from apps.transfers.models import TransferProposal

from .services import count_status, month_bounds, monthly

EXPIRY_WINDOW = 60


def this_month():
    return timezone.localdate().strftime("%Y-%m")


def risk_counts(forecasts):
    risks = [f.risk for f in forecasts]
    return {key: risks.count(key) for key in ("healthy", "before_delivery", "out")}


class StaffHomeView(APIView):
    permission_classes = [IsStoreManager]

    def get(self, request):
        facility = request.user.facility
        start, end = month_bounds(this_month())
        counted = StockCount.objects.filter(facility=facility, counted_on__gte=start, counted_on__lt=end)
        soon = date.today() + timedelta(days=EXPIRY_WINDOW)
        batches = Batch.objects.filter(facility=facility, quantity__gt=0, expires_on__lte=soon)
        incoming = TransferProposal.objects.filter(to_facility=facility, status="approved").first()
        return Response({
            "facility": facility.name,
            "next_delivery": facility.next_delivery,
            "counted": counted.values("medicine").distinct().count(),
            "total": Medicine.objects.count(),
            "risks": risk_counts(Forecast.objects.filter(facility=facility).select_related("facility")),
            "expiring": [{"id": b.id, "medicine": b.medicine.label, **batch_outlook(b)} for b in batches],
            "incoming_transfer": incoming and incoming.id,
        })


class DistrictSummaryView(APIView):
    permission_classes = [IsDistrictReader]

    def get(self, request):
        district = request.user.district
        forecasts = Forecast.objects.filter(facility__district=district).select_related("facility")
        status = report_status(district)
        late = [f["name"] for f in status if f["status"] != "counted"]
        return Response({
            "district": district,
            "risks": risk_counts(forecasts),
            "facilities": len(status),
            "counted": len(status) - len(late),
            "late": late,
            "transfers_suggested": TransferProposal.objects.filter(
                to_facility__district=district, status="proposed",
            ).count(),
        })


def report_status(district):
    return count_status(district, *month_bounds(this_month()))


class CountStatusView(APIView):
    permission_classes = [IsDistrictReader]

    def get(self, request):
        return Response(report_status(request.user.district))


class MonthlyReportView(APIView):
    permission_classes = [IsDistrictReader]

    def get(self, request):
        month = request.query_params.get("month", this_month())
        report = monthly(request.user.district, month)
        if request.query_params.get("export") != "csv":
            return Response(report)
        log_action(request.user, "report.export", request.user, month=month)
        response = HttpResponse(content_type="text/csv")
        response["Content-Disposition"] = f'attachment; filename="radar-{month}.csv"'
        writer = csv.writer(response)
        writer.writerow(["metric", "value"])
        for key, value in report.items():
            if key != "by_medicine":
                writer.writerow([key, value])
        for name, days in report["by_medicine"]:
            writer.writerow([f"stockout_days:{name}", days])
        return response
