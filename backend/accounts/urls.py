from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import RegisterView, ProfileView, UserDetailView, PendingOrganizersView, ApproveOrganizerView, AllOrganizersView, AllParticipantsView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('profile/', ProfileView.as_view(), name='profile'),
    path('me/', UserDetailView.as_view(), name='user_detail'),
    path('admin/pending-organizers/', PendingOrganizersView.as_view(), name='pending_organizers'),
    path('admin/approve-organizer/<int:pk>/', ApproveOrganizerView.as_view(), name='approve_organizer'),
    path('admin/all-organizers/', AllOrganizersView.as_view(), name='all_organizers'),
    path('admin/all-participants/', AllParticipantsView.as_view(), name='all_participants'),
]
