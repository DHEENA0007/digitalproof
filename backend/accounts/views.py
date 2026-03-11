from rest_framework import generics, permissions, status
from rest_framework.response import Response
from django.contrib.auth import get_user_model
from .serializers import RegisterSerializer, UserSerializer, OrganizerProfileSerializer, RegistrantProfileSerializer
from .models import OrganizerProfile, RegistrantProfile
from certificates.audit import log_action

User = get_user_model()

class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    permission_classes = (permissions.AllowAny,)
    serializer_class = RegisterSerializer

    def perform_create(self, serializer):
        user = serializer.save()
        log_action(user, "REGISTER_USER", self.request.META.get('REMOTE_ADDR'), f"Role: {user.role}")

class ProfileView(generics.RetrieveUpdateAPIView):
    permission_classes = (permissions.IsAuthenticated,)
    
    def get_serializer_class(self):
        if self.request.user.role == 'ORGANIZER':
            return OrganizerProfileSerializer
        return RegistrantProfileSerializer

    def get_object(self):
        if self.request.user.role == 'ORGANIZER':
            profile, created = OrganizerProfile.objects.get_or_create(user=self.request.user)
            return profile
        profile, created = RegistrantProfile.objects.get_or_create(user=self.request.user)
        return profile

    def perform_update(self, serializer):
        serializer.save()
        log_action(self.request.user, "UPDATE_PROFILE", self.request.META.get('REMOTE_ADDR'))

class UserDetailView(generics.RetrieveAPIView):
    permission_classes = (permissions.IsAuthenticated,)
    serializer_class = UserSerializer
    def get_object(self):
        return self.request.user

class PendingOrganizersView(generics.ListAPIView):
    permission_classes = (permissions.IsAdminUser,)
    serializer_class = OrganizerProfileSerializer
    queryset = OrganizerProfile.objects.filter(is_approved=False)

class ApproveOrganizerView(generics.UpdateAPIView):
    permission_classes = (permissions.IsAdminUser,)
    serializer_class = OrganizerProfileSerializer
    queryset = OrganizerProfile.objects.filter(is_approved=False)

    def perform_update(self, serializer):
        profile = serializer.save(is_approved=True)
        log_action(self.request.user, "APPROVE_ORGANIZER", self.request.META.get('REMOTE_ADDR'), f"Approved: {profile.organization_name}")

class AllOrganizersView(generics.ListAPIView):
    permission_classes = (permissions.IsAdminUser,)
    serializer_class = OrganizerProfileSerializer
    queryset = OrganizerProfile.objects.filter(user__is_staff=False)

class AllParticipantsView(generics.ListAPIView):
    permission_classes = (permissions.IsAdminUser,)
    serializer_class = RegistrantProfileSerializer
    queryset = RegistrantProfile.objects.filter(user__is_staff=False)
