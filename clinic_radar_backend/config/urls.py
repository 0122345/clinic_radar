from django.contrib import admin
from django.urls import include, path

api = [
    path("auth/", include("apps.accounts.urls")),
    path("", include("apps.inventory.urls")),
    path("", include("apps.transfers.urls")),
    path("", include("apps.alerts.urls")),
    path("public/", include("apps.public.urls")),
    path("reports/", include("apps.reports.urls")),
]

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include(api)),
]
