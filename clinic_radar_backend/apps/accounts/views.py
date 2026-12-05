import secrets

from django.conf import settings
from rest_framework import status
from rest_framework.authtoken.models import Token
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import AnonRateThrottle
from rest_framework.views import APIView

from apps.alerts.services.sms import send_sms
from apps.audit.services import log_action

from .models import OtpCode, User
from .serializers import LoginSerializer, UserSerializer, VerifySerializer

INVALID = {"detail": "Phone number or PIN is incorrect."}


class LoginThrottle(AnonRateThrottle):
    rate = "10/min"


def token_response(user):
    token, _ = Token.objects.get_or_create(user=user)
    log_action(user, "login", user)
    return Response({"token": token.key, "user": UserSerializer(user).data})


class LoginView(APIView):
    permission_classes = [AllowAny]
    throttle_classes = [LoginThrottle]

    def post(self, request):
        data = LoginSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        user = User.objects.filter(phone=data.validated_data["phone"], is_active=True).first()
        if not user or not user.check_password(data.validated_data["pin"]):
            return Response(INVALID, status=status.HTTP_401_UNAUTHORIZED)
        if not user.needs_otp:
            return token_response(user)
        code = f"{secrets.randbelow(10**6):06d}"
        OtpCode.issue(user, code, settings.RADAR["OTP_TTL_MINUTES"])
        send_sms(user.phone, f"Stock-out Radar code: {code}")
        return Response({"otp_required": True}, status=status.HTTP_202_ACCEPTED)


class VerifyView(APIView):
    permission_classes = [AllowAny]
    throttle_classes = [LoginThrottle]

    def post(self, request):
        data = VerifySerializer(data=request.data)
        data.is_valid(raise_exception=True)
        user = User.objects.filter(phone=data.validated_data["phone"], is_active=True).first()
        otp = user and user.otp_codes.filter(used=False).order_by("-expires_at").first()
        if not otp or not otp.matches(data.validated_data["code"]):
            return Response({"detail": "The code is wrong or has expired."}, status=400)
        otp.used = True
        otp.save(update_fields=["used"])
        return token_response(user)


class MeView(APIView):
    def get(self, request):
        return Response(UserSerializer(request.user).data)

    def patch(self, request):
        serializer = UserSerializer(request.user, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)


class LogoutView(APIView):
    def post(self, request):
        Token.objects.filter(user=request.user).delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
