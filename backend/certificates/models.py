from django.db import models
from django.conf import settings
from events.models import Event

User = settings.AUTH_USER_MODEL

class Certificate(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='certificates')
    event = models.ForeignKey(Event, on_delete=models.CASCADE, related_name='issued_certificates')
    certificate_id = models.CharField(max_length=100, unique=True)
    issue_date = models.DateTimeField(auto_now_add=True)
    verification_hash = models.CharField(max_length=255)
    pdf_file = models.FileField(upload_to='certificates/')
    status = models.CharField(max_length=20, choices=(('VALID', 'Valid'), ('REVOKED', 'Revoked')), default='VALID')

    def __str__(self):
        return f"Cert {self.certificate_id} for {self.user.username}"

class AuditLog(models.Model):
    user = models.ForeignKey(User, on_delete=models.SET_NULL, null=True)
    action = models.CharField(max_length=255)
    timestamp = models.DateTimeField(auto_now_add=True)
    ip_address = models.GenericIPAddressField(null=True, blank=True)
    details = models.TextField(null=True, blank=True)

    def __str__(self):
        return f"{self.action} by {self.user.username if self.user else 'System'}"
