from rest_framework import viewsets, permissions, views, status
from rest_framework.response import Response
from .models import Certificate
from .serializers import CertificateSerializer

class CertificateViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Certificate.objects.all()
    serializer_class = CertificateSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        if self.request.user.role == 'ORGANIZER':
            return Certificate.objects.filter(event__organizer=self.request.user)
        return Certificate.objects.filter(user=self.request.user)

class VerificationView(views.APIView):
    permission_classes = [permissions.AllowAny]
    def get(self, request, cert_id):
        try:
            cert = Certificate.objects.get(certificate_id=cert_id)
            return Response({
                "name": cert.user.get_full_name() or cert.user.username,
                "event": cert.event.title,
                "date": cert.issue_date,
                "organizer": cert.event.organizer.username,
                "status": cert.status
            })
        except Certificate.DoesNotExist:
            return Response({"error": "Certificate not found"}, status=status.HTTP_404_NOT_FOUND)
