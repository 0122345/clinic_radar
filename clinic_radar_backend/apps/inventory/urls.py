from rest_framework.routers import DefaultRouter

from .views import BatchViewSet, FacilityViewSet, ForecastViewSet, MedicineViewSet, StockCountViewSet

router = DefaultRouter()
router.register("facilities", FacilityViewSet, basename="facility")
router.register("medicines", MedicineViewSet, basename="medicine")
router.register("counts", StockCountViewSet, basename="count")
router.register("batches", BatchViewSet, basename="batch")
router.register("forecasts", ForecastViewSet, basename="forecast")

urlpatterns = router.urls
