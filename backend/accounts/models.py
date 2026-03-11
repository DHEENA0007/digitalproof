from django.db import models
from django.contrib.auth.models import AbstractUser

class User(AbstractUser):
    ROLE_CHOICES = (
        ('ORGANIZER', 'Organizer'),
        ('REGISTRANT', 'Registrant'),
    )
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='REGISTRANT')
    email = models.EmailField(unique=True)

    def __str__(self):
        return self.username

class OrganizerProfile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='organizer_profile')
    organization_name = models.CharField(max_length=255)
    verification_details = models.TextField()
    is_approved = models.BooleanField(default=False)
    official_email = models.EmailField()

    def __str__(self):
        return self.organization_name

class RegistrantProfile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='registrant_profile')
    institution = models.CharField(max_length=255)
    phone = models.CharField(max_length=20)
    profile_photo = models.ImageField(upload_to='profiles/', null=True, blank=True)

    def __str__(self):
        return self.user.username
