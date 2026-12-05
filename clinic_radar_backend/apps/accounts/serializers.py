from rest_framework import serializers

from .models import User


class LoginSerializer(serializers.Serializer):
    phone = serializers.CharField(max_length=20)
    pin = serializers.CharField(min_length=4, max_length=12, write_only=True)


class VerifySerializer(serializers.Serializer):
    phone = serializers.CharField(max_length=20)
    code = serializers.RegexField(r"^\d{6}$")


class UserSerializer(serializers.ModelSerializer):
    name = serializers.CharField(source="get_full_name", read_only=True)
    facility_name = serializers.CharField(source="facility.name", default=None, read_only=True)

    class Meta:
        model = User
        fields = ["id", "name", "phone", "role", "district", "facility", "facility_name", "language"]
        read_only_fields = ["id", "phone", "role", "district", "facility"]
