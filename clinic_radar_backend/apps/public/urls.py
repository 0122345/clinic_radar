from django.urls import path

from .views import (
    AvailabilityView, FacilityStatusView, MedicineSearchView,
    PublicSettingsView, SubscribeView,
)

urlpatterns = [
    path("medicines/", MedicineSearchView.as_view()),
    path("medicines/<int:medicine_id>/availability/", AvailabilityView.as_view()),
    path("facilities/<int:facility_id>/", FacilityStatusView.as_view()),
    path("subscriptions/", SubscribeView.as_view()),
    path("settings/", PublicSettingsView.as_view()),
]
