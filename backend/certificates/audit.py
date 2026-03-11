from .models import AuditLog

def log_action(user, action, ip_address=None, details=None):
    """
    Helper function to create audit log entries.
    """
    try:
        AuditLog.objects.create(
            user=user if user and user.is_authenticated else None,
            action=action,
            ip_address=ip_address,
            details=details
        )
    except Exception as e:
        # Don't let logging failure break the app flow
        print(f"Failed to create audit log: {e}")
