from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    EventViewSet, RegistrationViewSet, CheckInView, 
    RotateCodeView, InternshipStatsView, EventAttendanceView,
    FraudDetectionView
)

router = DefaultRouter()
router.register(r'events', EventViewSet)
router.register(r'registrations', RegistrationViewSet)

urlpatterns = [
    path('', include(router.urls)),
    path('checkin/', CheckInView.as_view(), name='checkin'),
    path('rotate-code/<int:event_id>/', RotateCodeView.as_view(), name='rotate-code'),
    path('stats/<int:event_id>/', InternshipStatsView.as_view(), name='stats'),
    path('attendance/<int:event_id>/', EventAttendanceView.as_view(), name='event-attendance'),
    path('fraud/<int:event_id>/', FraudDetectionView.as_view(), name='fraud-detection'),
]
