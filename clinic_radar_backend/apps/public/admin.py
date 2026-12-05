from django.contrib import admin

from .models import PublicSettings


@admin.register(PublicSettings)
class PublicSettingsAdmin(admin.ModelAdmin):
    list_display = ["district", "enabled", "low_threshold_days", "hide_after_days", "enabled_at"]
    filter_horizontal = ["medicines"]
