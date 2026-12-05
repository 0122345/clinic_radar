from io import StringIO

from django.core.management import call_command
from rest_framework.test import APITestCase

from apps.accounts.models import User


class SeededEndpointTests(APITestCase):
    @classmethod
    def setUpTestData(cls):
        call_command("seed_demo", stdout=StringIO())

    def as_user(self, phone):
        self.client.force_authenticate(User.objects.get(phone=phone))

    def test_store_manager_screens(self):
        self.as_user("+250785550142")
        for url in ["/api/reports/staff-home/", "/api/forecasts/mine/", "/api/batches/",
                    "/api/medicines/", "/api/transfers/", "/api/alerts/"]:
            self.assertEqual(self.client.get(url).status_code, 200, url)

    def test_pharmacist_screens(self):
        self.as_user("+250788000001")
        self.assertEqual(self.client.post("/api/transfers/generate/").status_code, 200)
        for url in ["/api/reports/district/", "/api/forecasts/", "/api/reports/count-status/",
                    "/api/reports/monthly/", "/api/reports/monthly/?export=csv", "/api/public/settings/"]:
            self.assertEqual(self.client.get(url).status_code, 200, url)

    def test_public_search(self):
        found = self.client.get("/api/public/medicines/?q=amox").data
        self.assertTrue(found)
        rows = self.client.get(f"/api/public/medicines/{found[0]['id']}/availability/?lat=-1.95&lng=30.12")
        self.assertEqual(rows.status_code, 200)
        self.assertIn("distance_km", rows.data[0])
