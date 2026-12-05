from datetime import date, timedelta
from types import SimpleNamespace
from uuid import uuid4

from django.test import SimpleTestCase
from rest_framework.test import APITestCase

from apps.accounts.models import Role, User

from .models import Facility, Medicine, StockCount
from .services.forecast import estimate, periods

START = date(2026, 6, 1)


def count(day, on_hand, received=0, lost=0):
    return SimpleNamespace(counted_on=START + timedelta(days=day), on_hand=on_hand, received=received, lost=lost)


class ForecastMathTests(SimpleTestCase):
    def test_not_enough_data_below_three_periods(self):
        result = estimate([count(0, 300), count(30, 200), count(60, 100)])
        self.assertFalse(result["enough_data"])

    def test_steady_use_gives_days_left(self):
        history = [count(0, 400), count(30, 300), count(60, 200), count(90, 100)]
        result = estimate(history, today=START + timedelta(days=90))
        self.assertTrue(result["enough_data"])
        self.assertAlmostEqual(result["daily_use"], 3.33, places=1)
        self.assertAlmostEqual(result["days_left"], 30, delta=1)

    def test_periods_ending_at_zero_are_dropped(self):
        history = [count(0, 100), count(30, 0), count(60, 90, received=120)]
        self.assertTrue(periods(history)[0].hit_zero)
        self.assertFalse(periods(history)[1].hit_zero)


class CountApiTests(APITestCase):
    def setUp(self):
        self.facility = Facility.objects.create(
            code="F1", name="Kimironko HC", district="Gasabo", sector="Kimironko",
            latitude=-1.94, longitude=30.12,
        )
        self.medicine = Medicine.objects.create(code="M1", name="Coartem", form="Tablets")
        self.user = User.objects.create_user(
            username="sm", phone="+250780000001", password="123456",
            role=Role.STORE_MANAGER, district="Gasabo", facility=self.facility,
        )
        self.client.force_authenticate(self.user)

    def post(self, **fields):
        body = {"client_id": str(uuid4()), "medicine": self.medicine.id,
                "counted_on": "2026-11-30", "on_hand": 90, **fields}
        return self.client.post("/api/counts/", body, format="json")

    def test_same_client_id_is_saved_once(self):
        body_id = str(uuid4())
        self.post(client_id=body_id)
        again = self.post(client_id=body_id)
        self.assertEqual(again.status_code, 200)
        self.assertEqual(StockCount.objects.count(), 1)

    def test_rise_without_delivery_needs_confirmation(self):
        self.post()
        response = self.post(on_hand=420, counted_on="2026-12-01")
        self.assertEqual(response.status_code, 409)
        self.assertEqual(response.data["warnings"][0]["code"], "rose_without_delivery")
        confirmed = self.post(on_hand=420, counted_on="2026-12-01", confirmed=True)
        self.assertEqual(confirmed.status_code, 201)
