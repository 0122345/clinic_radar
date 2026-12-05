import hmac
import os

from rest_framework import mixins, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsStaff
from apps.audit.services import log_action

from .models import Alert
from .serializers import AlertSerializer, DismissSerializer, InboundSmsSerializer
from .services.keywords import reply_to
from .services.sms import send_sms


class AlertViewSet(mixins.ListModelMixin, mixins.RetrieveModelMixin, viewsets.GenericViewSet):
    serializer_class = AlertSerializer
    permission_classes = [IsStaff]

    def get_queryset(self):
        queryset = Alert.objects.select_related("facility", "medicine")
        return queryset.filter(sent_to=self.request.user, dismissed_reason="")

    @action(detail=True, methods=["post"])
    def dismiss(self, request, pk=None):
        alert = self.get_object()
        data = DismissSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        alert.dismissed_reason = data.validated_data["reason"]
        alert.save(update_fields=["dismissed_reason"])
        log_action(request.user, "alert.dismiss", alert, reason=alert.dismissed_reason)
        return Response(self.get_serializer(alert).data)

    @action(detail=True, methods=["post"])
    def read(self, request, pk=None):
        alert = self.get_object()
        alert.read = True
        alert.save(update_fields=["read"])
        return Response(self.get_serializer(alert).data)


class InboundSmsView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        expected = os.environ.get("SMS_WEBHOOK_TOKEN", "")
        given = request.headers.get("X-Webhook-Token", "")
        if not expected or not hmac.compare_digest(expected, given):
            return Response({"detail": "Invalid webhook token."}, status=403)
        data = InboundSmsSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        reply = reply_to(data.validated_data["sender"], data.validated_data["text"])
        send_sms(data.validated_data["sender"], reply)
        return Response({"reply": reply})
