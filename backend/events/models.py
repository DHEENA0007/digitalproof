from django.db import models
from django.conf import settings

User = settings.AUTH_USER_MODEL

class Event(models.Model):
    EVENT_TYPE_CHOICES = (
        ('WORKSHOP', 'Workshop'),
        ('SEMINAR', 'Seminar'),
        ('INTERNSHIP', 'Internship'),
    )
    organizer = models.ForeignKey(User, on_delete=models.CASCADE, related_name='organized_events')
    title = models.CharField(max_length=255)
    description = models.TextField()
    event_type = models.CharField(max_length=20, choices=EVENT_TYPE_CHOICES, default='WORKSHOP')
    start_date = models.DateField()
    end_date = models.DateField()
    
    # Check-in time windows
    checkin_start = models.TimeField()
    checkin_end = models.TimeField()
    grace_time = models.IntegerField(default=5)  # minutes
    
    # Geo-fencing
    latitude = models.FloatField()
    longitude = models.FloatField()
    radius = models.FloatField(help_text="In meters")
    
    # Internship specific
    min_attendance_days = models.IntegerField(default=1, help_text="Required days for completion/certificate")
    
    max_participants = models.IntegerField(default=100)
    verification_mode = models.CharField(max_length=20, choices=(('CODE', 'Code'), ('QR', 'QR'), ('BOTH', 'Both')), default='BOTH')
    
    dynamic_code = models.CharField(max_length=10, blank=True, null=True)
    code_updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return self.title

class Registration(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='event_registrations')
    event = models.ForeignKey(Event, on_delete=models.CASCADE, related_name='registrants')
    registered_at = models.DateTimeField(auto_now_add=True)
    status = models.CharField(max_length=20, choices=(('PENDING', 'Pending'), ('APPROVED', 'Approved'), ('REJECTED', 'Rejected')), default='APPROVED')

    class Meta:
        unique_together = ('user', 'event')

class Attendance(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='attendance_logs')
    event = models.ForeignKey(Event, on_delete=models.CASCADE, related_name='attendance_logs')
    timestamp = models.DateTimeField(auto_now_add=True)
    latitude = models.FloatField()
    longitude = models.FloatField()
    validation_status = models.CharField(max_length=20, choices=(
        ('SUCCESS', 'Success'),
        ('FAILED_LOC', 'Failed Location'),
        ('FAILED_TIME', 'Failed Time'),
        ('FAILED_CODE', 'Failed Code')
    ), default='SUCCESS')
    ip_address = models.GenericIPAddressField(null=True, blank=True)
    device_id = models.CharField(max_length=255, null=True, blank=True)
    
    def __str__(self):
        return f"{self.user.username} - {self.event.title} - {self.validation_status}"
