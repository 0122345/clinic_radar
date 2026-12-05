from django.contrib.auth.hashers import check_password, make_password
from django.contrib.auth.models import AbstractUser
from django.db import models
from django.utils import timezone


class Role(models.TextChoices):
    STORE_MANAGER = "store_manager", "Facility store manager"
    PHARMACIST = "pharmacist", "District pharmacist"
    HEALTH_OFFICER = "health_officer", "District health officer"
    ADMIN = "admin", "System admin"


DISTRICT_ROLES = {Role.PHARMACIST, Role.HEALTH_OFFICER, Role.ADMIN}


class User(AbstractUser):
    phone = models.CharField(max_length=20, unique=True)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.STORE_MANAGER)
    district = models.CharField(max_length=80, blank=True)
    facility = models.ForeignKey(
        "inventory.Facility",
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name="staff",
    )
    language = models.CharField(max_length=2, default="rw")

    @property
    def needs_otp(self):
        return self.role in DISTRICT_ROLES

    def __str__(self):
        return f"{self.get_full_name() or self.phone} ({self.get_role_display()})"


class OtpCode(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="otp_codes")
    code_hash = models.CharField(max_length=128)
    expires_at = models.DateTimeField()
    used = models.BooleanField(default=False)

    @classmethod
    def issue(cls, user, code, ttl):
        cls.objects.filter(user=user, used=False).update(used=True)
        expires = timezone.now() + timezone.timedelta(minutes=ttl)
        return cls.objects.create(user=user, code_hash=make_password(code), expires_at=expires)

    def matches(self, code):
        fresh = not self.used and self.expires_at > timezone.now()
        return fresh and check_password(code, self.code_hash)
