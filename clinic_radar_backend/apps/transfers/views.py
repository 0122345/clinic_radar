from django.db import transaction
from django.db.models import Q
from django.utils import timezone
from rest_framework import mixins, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response

from apps.accounts.models import Role
from apps.accounts.permissions import IsPharmacist, IsStaff, IsStoreManager
from apps.alerts.models import Alert
from apps.audit.services import log_action

from .models import TransferProposal
from .serializers import ApproveSerializer, ReasonSerializer, TransferSerializer
from .services.proposals import generate

Status = TransferProposal.Status


def notify_facilities(transfer, message):
    for facility in (transfer.from_facility, transfer.to_facility):
        for user in facility.staff.filter(role=Role.STORE_MANAGER):
            Alert.objects.create(
                kind=Alert.Kind.TRANSFER, facility=facility, medicine=transfer.medicine,
                message=message, sent_to=user,
            )


class TransferViewSet(mixins.ListModelMixin, mixins.RetrieveModelMixin, viewsets.GenericViewSet):
    serializer_class = TransferSerializer
    permission_classes = [IsStaff]

    def get_queryset(self):
        user = self.request.user
        queryset = TransferProposal.objects.select_related(
            "from_facility", "to_facility", "medicine", "batch",
        )
        if user.role == Role.STORE_MANAGER:
            mine = Q(from_facility=user.facility) | Q(to_facility=user.facility)
            return queryset.filter(mine).exclude(status=Status.PROPOSED)
        status = self.request.query_params.get("status")
        queryset = queryset.filter(to_facility__district=user.district)
        return queryset.filter(status=status) if status else queryset

    def decide(self, transfer, status, **fields):
        if transfer.status != Status.PROPOSED:
            raise ValidationError({"detail": "This proposal was already decided."})
        for key, value in fields.items():
            setattr(transfer, key, value)
        transfer.status, transfer.approver = status, self.request.user
        transfer.decided_at = timezone.now()
        transfer.save()
        log_action(self.request.user, f"transfer.{status}", transfer, **fields)
        return Response(self.get_serializer(transfer).data)

    @action(detail=False, methods=["post"], permission_classes=[IsPharmacist])
    def generate(self, request):
        created = generate(request.user.district)
        return Response(self.get_serializer(created, many=True).data)

    @action(detail=True, methods=["post"], permission_classes=[IsPharmacist])
    def approve(self, request, pk=None):
        transfer = self.get_object()
        data = ApproveSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        quantity = data.validated_data.get("quantity", transfer.quantity)
        with transaction.atomic():
            response = self.decide(transfer, Status.APPROVED, quantity=quantity)
            message = f"Approved: move {quantity} {transfer.medicine.label} from {transfer.from_facility} to {transfer.to_facility}."
            notify_facilities(transfer, message)
        return response

    @action(detail=True, methods=["post"], permission_classes=[IsPharmacist])
    def reject(self, request, pk=None):
        data = ReasonSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        return self.decide(self.get_object(), Status.REJECTED, reject_reason=data.validated_data["reason"])

    @action(detail=True, methods=["post"], permission_classes=[IsStoreManager])
    def receive(self, request, pk=None):
        transfer = self.get_object()
        if transfer.to_facility != request.user.facility or transfer.status != Status.APPROVED:
            raise ValidationError({"detail": "Only the receiving centre can confirm an approved transfer."})
        problem = request.data.get("problem")
        transfer.status = Status.PROBLEM if problem else Status.RECEIVED
        transfer.reject_reason = problem or ""
        transfer.received_at = timezone.now()
        transfer.save()
        log_action(request.user, f"transfer.{transfer.status}", transfer, problem=problem)
        return Response(self.get_serializer(transfer).data)
