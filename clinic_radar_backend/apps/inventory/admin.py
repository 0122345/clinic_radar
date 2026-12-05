from django.contrib import admin

from .models import Batch, Facility, Forecast, Medicine, StockCount


@admin.register(Facility)
class FacilityAdmin(admin.ModelAdmin):
    list_display = ["code", "name", "kind", "district", "sector", "next_delivery"]
    list_filter = ["district", "kind"]
    search_fields = ["code", "name"]


@admin.register(Medicine)
class MedicineAdmin(admin.ModelAdmin):
    list_display = ["code", "name", "strength", "form", "unit", "hospital_only"]
    search_fields = ["code", "name"]


@admin.register(StockCount)
class StockCountAdmin(admin.ModelAdmin):
    list_display = ["facility", "medicine", "counted_on", "on_hand", "received", "lost", "source"]
    list_filter = ["facility", "source"]
    date_hierarchy = "counted_on"

    def has_change_permission(self, request, obj=None):
        return False


@admin.register(Batch)
class BatchAdmin(admin.ModelAdmin):
    list_display = ["batch_no", "facility", "medicine", "quantity", "expires_on"]
    list_filter = ["facility"]


@admin.register(Forecast)
class ForecastAdmin(admin.ModelAdmin):
    list_display = ["facility", "medicine", "on_hand", "days_left", "low_date", "high_date", "enough_data"]
    list_filter = ["facility", "enough_data"]
