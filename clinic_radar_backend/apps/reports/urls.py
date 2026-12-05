from django.urls import path

from .views import CountStatusView, DistrictSummaryView, MonthlyReportView, StaffHomeView

urlpatterns = [
    path("staff-home/", StaffHomeView.as_view()),
    path("district/", DistrictSummaryView.as_view()),
    path("count-status/", CountStatusView.as_view()),
    path("monthly/", MonthlyReportView.as_view()),
]
