from django.contrib import admin

from .models import TransferProposal


@admin.register(TransferProposal)
class TransferProposalAdmin(admin.ModelAdmin):
    list_display = ["created_at", "medicine", "from_facility", "to_facility", "quantity", "status"]
    list_filter = ["status", "medicine"]
