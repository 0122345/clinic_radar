from datetime import date, timedelta

from rest_framework.test import APITestCase

from apps.inventory.models import Facility, Forecast, Medicine

from .models import PublicSettings


class PublicViewTests(APITestCase):
    def setUp(self):
        self.facility = Facility.objects.create(
            code="F1", name="Remera HC", district="Gasabo", sector="Remera",
            latitude=-1.95, longitude=30.11, next_delivery=date.today() + timedelta(days=20),
        )
        self.medicine = Medicine.objects.create(code="M1", name="Amoxicillin", strength="250 mg", form="Caps")
        Forecast.objects.create(
            facility=self.facility, medicine=self.medicine, on_hand=600,
            counted_on=date.today(), daily_use=10, days_left=60, enough_data=True,
        )

    def test_hidden_until_district_switches_it_on(self):
        rows = self.client.get(f"/api/public/medicines/{self.medicine.id}/availability/").data
        self.assertEqual(rows, [])

    def test_shows_status_words_without_quantities(self):
        PublicSettings.objects.create(district="Gasabo", enabled=True)
        rows = self.client.get(f"/api/public/medicines/{self.medicine.id}/availability/").data
        self.assertEqual(rows[0]["status"], "available")
        self.assertNotIn("on_hand", rows[0])

    def test_subscription_requires_consent(self):
        body = {"phone": "+250781234567", "medicine": self.medicine.id,
                "facilities": [self.facility.id], "consent": False}
        response = self.client.post("/api/public/subscriptions/", body, format="json")
        self.assertEqual(response.status_code, 400)
