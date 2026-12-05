from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin

from .models import User


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    list_display = ["phone", "first_name", "last_name", "role", "district", "facility", "is_active"]
    list_filter = ["role", "district", "is_active"]
    search_fields = ["phone", "first_name", "last_name"]
    fieldsets = BaseUserAdmin.fieldsets + (
        ("Clinic Radar", {"fields": ("phone", "role", "district", "facility", "language")}),
    )
    add_fieldsets = BaseUserAdmin.add_fieldsets + (
        ("Clinic Radar", {"fields": ("phone", "role", "district", "facility")}),
    )
