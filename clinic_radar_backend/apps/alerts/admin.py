from django.contrib import admin

from .models import Alert, Subscription


@admin.register(Alert)
class AlertAdmin(admin.ModelAdmin):
    list_display = ["sent_at", "kind", "facility", "medicine", "sent_to", "read"]
    list_filter = ["kind", "read"]


@admin.register(Subscription)
class SubscriptionAdmin(admin.ModelAdmin):
    list_display = ["phone", "medicine", "channel", "consented_at"]
    search_fields = ["phone"]
