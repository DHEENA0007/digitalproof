from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CertificateViewSet, VerificationView

router = DefaultRouter()
router.register(r'certificates', CertificateViewSet)

urlpatterns = [
    path('', include(router.urls)),
    path('verify/<str:cert_id>/', VerificationView.as_view(), name='verify'),
]
