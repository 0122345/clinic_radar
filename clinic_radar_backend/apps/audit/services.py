from .models import AuditLog


def log_action(actor, action, target, **details):
    user = actor if getattr(actor, "is_authenticated", False) else None
    return AuditLog.objects.create(
        actor=user,
        action=action,
        target_type=type(target).__name__,
        target_id=str(getattr(target, "pk", "")),
        details=details,
    )
