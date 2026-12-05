from unittest import mock

from rest_framework.test import APITestCase

from .models import Role, User


class LoginTests(APITestCase):
    def make(self, role, phone):
        return User.objects.create_user(username=phone, phone=phone, password="123456", role=role)

    def test_store_manager_gets_token(self):
        self.make(Role.STORE_MANAGER, "+250780000010")
        response = self.client.post("/api/auth/login/", {"phone": "+250780000010", "pin": "123456"})
        self.assertEqual(response.status_code, 200)
        self.assertIn("token", response.data)

    def test_wrong_pin_is_rejected(self):
        self.make(Role.STORE_MANAGER, "+250780000011")
        response = self.client.post("/api/auth/login/", {"phone": "+250780000011", "pin": "000000"})
        self.assertEqual(response.status_code, 401)

    @mock.patch("apps.accounts.views.secrets.randbelow", return_value=123456)
    def test_pharmacist_needs_sms_code(self, _):
        self.make(Role.PHARMACIST, "+250780000012")
        first = self.client.post("/api/auth/login/", {"phone": "+250780000012", "pin": "123456"})
        self.assertEqual(first.status_code, 202)
        second = self.client.post("/api/auth/verify/", {"phone": "+250780000012", "code": "123456"})
        self.assertEqual(second.status_code, 200)
        self.assertIn("token", second.data)
