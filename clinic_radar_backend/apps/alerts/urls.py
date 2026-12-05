from django.urls import path
from rest_framework.routers import DefaultRouter

from .views import AlertViewSet, InboundSmsView

router = DefaultRouter()
router.register("alerts", AlertViewSet, basename="alert")

urlpatterns = [path("sms/inbound/", InboundSmsView.as_view()), *router.urls]
