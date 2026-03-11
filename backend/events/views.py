from rest_framework import viewsets, permissions, status, views
from rest_framework.response import Response
from .models import Event, Registration, Attendance
from .serializers import EventSerializer, RegistrationSerializer, AttendanceSerializer
from certificates.models import Certificate
from certificates.utils import generate_certificate_pdf
from certificates.audit import log_action
from django.utils import timezone
from django.db.models import Count
import math
import random
import string
import hashlib

def calculate_distance(lat1, lon1, lat2, lon2):
    R = 6371e3
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    delta_phi = math.radians(lat2 - lat1)
    delta_lambda = math.radians(lon2 - lon1)
    a = math.sin(delta_phi / 2)**2 + math.cos(phi1) * math.cos(phi2) * math.sin(delta_lambda / 2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
    return R * c

class EventViewSet(viewsets.ModelViewSet):
    queryset = Event.objects.all()
    serializer_class = EventSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        event = serializer.save(organizer=self.request.user)
        log_action(self.request.user, "CREATE_EVENT", self.request.META.get('REMOTE_ADDR'), f"Event: {event.title}")

    def get_queryset(self):
        if self.request.user.role == 'ORGANIZER':
            return Event.objects.filter(organizer=self.request.user)
        return Event.objects.all()

class RegistrationViewSet(viewsets.ModelViewSet):
    queryset = Registration.objects.all()
    serializer_class = RegistrationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        reg = serializer.save(user=self.request.user)
        log_action(self.request.user, "REGISTER_EVENT", self.request.META.get('REMOTE_ADDR'), f"Event ID: {reg.event.id}")

    def get_queryset(self):
        if self.request.user.role == 'ORGANIZER':
            return Registration.objects.filter(event__organizer=self.request.user)
        return Registration.objects.filter(user=self.request.user)

class CheckInView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        event_id = request.data.get('event_id')
        code = request.data.get('code')
        lat = float(request.data.get('latitude'))
        lon = float(request.data.get('longitude'))
        
        try:
            event = Event.objects.get(id=event_id)
        except Event.DoesNotExist:
            return Response({"error": "Event not found"}, status=status.HTTP_404_NOT_FOUND)

        # 1. Check if user is registered
        if not Registration.objects.filter(user=request.user, event=event, status='APPROVED').exists():
            log_action(request.user, "CHECKIN_FAILED_REG", request.META.get('REMOTE_ADDR'), f"Event: {event.title}")
            return Response({"error": "User not registered for this event"}, status=status.HTTP_403_FORBIDDEN)

        from datetime import datetime, timedelta
        # 2. Check Time Window with Grace Time
        now = timezone.localtime(timezone.now())
        today = now.date()

        # Construct aware datetimes for robust comparison
        # We assume event times are stored as local wall-clock time
        try:
             start_dt = timezone.make_aware(datetime.combine(today, event.checkin_start))
             end_dt = timezone.make_aware(datetime.combine(today, event.checkin_end))
        except ValueError:
             # Fallback if make_aware fails (e.g. if time already has tzinfo, though TimeField usually doesn't)
             start_dt = datetime.combine(today, event.checkin_start).replace(tzinfo=now.tzinfo)
             end_dt = datetime.combine(today, event.checkin_end).replace(tzinfo=now.tzinfo)

        # Apply Grace Time
        if event.grace_time > 0:
            end_dt += timedelta(minutes=event.grace_time)

        if not (start_dt <= now <= end_dt):
            log_action(request.user, "CHECKIN_FAILED_TIME", request.META.get('REMOTE_ADDR'), f"Event: {event.title} (Time: {now.time()})")
            return Response({
                "error": f"Check-in window closed. (Allowed until {end_dt.time().strftime('%H:%M')})", 
                "status": "FAILED_TIME"
            }, status=status.HTTP_400_BAD_REQUEST)

        # 3. Check Geo-fence
        dist = calculate_distance(lat, lon, event.latitude, event.longitude)
        if dist > event.radius:
            Attendance.objects.create(
                user=request.user, event=event, latitude=lat, longitude=lon, 
                validation_status='FAILED_LOC', ip_address=request.META.get('REMOTE_ADDR')
            )
            log_action(request.user, "CHECKIN_FAILED_LOC", request.META.get('REMOTE_ADDR'), f"Event: {event.title}, Dist: {dist:.1f}m")
            return Response({"error": f"Outside allowed radius ({dist:.2f}m > {event.radius}m)", "status": "FAILED_LOC"}, status=status.HTTP_400_BAD_REQUEST)

        # 4. Check Code (if applicable)
        if event.verification_mode in ['CODE', 'BOTH']:
            # Check if code is expired (15 minutes)
            if event.code_updated_at:
                time_diff = (timezone.now() - event.code_updated_at).total_seconds()
                if time_diff > 900: # 15 minutes
                     return Response({"error": "Code expired. Ask organizer to refresh.", "status": "FAILED_CODE"}, status=status.HTTP_400_BAD_REQUEST)
            
            if event.dynamic_code and code != event.dynamic_code:
                Attendance.objects.create(
                    user=request.user, event=event, latitude=lat, longitude=lon, 
                    validation_status='FAILED_CODE', ip_address=request.META.get('REMOTE_ADDR')
                )
                log_action(request.user, "CHECKIN_FAILED_CODE", request.META.get('REMOTE_ADDR'), f"Event: {event.title}, Code: {code}")
                return Response({"error": "Invalid dynamic code", "status": "FAILED_CODE"}, status=status.HTTP_400_BAD_REQUEST)

        # 5. Check for duplicate check-in
        today = timezone.localtime(timezone.now()).date()
        if Attendance.objects.filter(user=request.user, event=event, validation_status='SUCCESS', timestamp__date=today).exists():
             return Response({"error": "Already checked in today", "status": "DUPLICATE"}, status=status.HTTP_400_BAD_REQUEST)

        # Success
        Attendance.objects.create(
            user=request.user, event=event, latitude=lat, longitude=lon, 
            validation_status='SUCCESS', ip_address=request.META.get('REMOTE_ADDR')
        )
        log_action(request.user, "CHECKIN_SUCCESS", request.META.get('REMOTE_ADDR'), f"Event: {event.title}")

        # Check for certificate eligibility
        attendance_count = Attendance.objects.filter(user=request.user, event=event, validation_status='SUCCESS').values('timestamp__date').distinct().count()
        if attendance_count >= event.min_attendance_days:
            if not Certificate.objects.filter(user=request.user, event=event).exists():
                cert_id = f"CERT-{event.id}-{request.user.id}-{hashlib.md5(str(timezone.now()).encode()).hexdigest()[:6].upper()}"
                pdf_path = generate_certificate_pdf(
                    request.user.get_full_name() or request.user.username,
                    event.title,
                    timezone.now().strftime('%Y-%m-%d'),
                    cert_id,
                    event.organizer.get_full_name() or event.organizer.username
                )
                Certificate.objects.create(
                    user=request.user,
                    event=event,
                    certificate_id=cert_id,
                    verification_hash=hashlib.sha256(cert_id.encode()).hexdigest(),
                    pdf_file=pdf_path
                )
                log_action(request.user, "CERTIFICATE_ISSUED", request.META.get('REMOTE_ADDR'), f"Cert ID: {cert_id}")

        return Response({"message": "Successfully checked in", "status": "SUCCESS", "attendance_count": attendance_count})

class RotateCodeView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, event_id):
        try:
            event = Event.objects.get(id=event_id, organizer=request.user)
            new_code = ''.join(random.choices(string.digits, k=6))
            event.dynamic_code = new_code
            event.code_updated_at = timezone.now()
            event.save()
            log_action(request.user, "CODE_ROTATED", request.META.get('REMOTE_ADDR'), f"Event: {event.title}")
            return Response({"code": new_code})
        except Event.DoesNotExist:
            return Response({"error": "Event not found or unauthorized"}, status=status.HTTP_404_NOT_FOUND)

class InternshipStatsView(views.APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, event_id):
        try:
            event = Event.objects.get(id=event_id)
            today = timezone.localtime(timezone.now()).date()
            
            attendance_qs = Attendance.objects.filter(
                user=request.user, 
                event=event, 
                validation_status='SUCCESS'
            )
            
            attendance_days = attendance_qs.values('timestamp__date').distinct().count()
            checked_in_today = attendance_qs.filter(timestamp__date=today).exists()
            
            return Response({
                "days_completed": attendance_days,
                "required_days": event.min_attendance_days,
                "percentage": min(100, (attendance_days / event.min_attendance_days) * 100) if event.min_attendance_days > 0 else 0,
                "eligible": attendance_days >= event.min_attendance_days,
                "checked_in_today": checked_in_today
            })
        except Event.DoesNotExist:
            return Response({"error": "Event not found"}, status=status.HTTP_404_NOT_FOUND)

class EventAttendanceView(views.APIView):
    """Organizer view for event attendance overview"""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, event_id):
        try:
            event = Event.objects.get(id=event_id)
            
            # Permission check: only organizer or admin
            if request.user.role == 'ORGANIZER' and event.organizer != request.user:
                return Response({"error": "Unauthorized"}, status=status.HTTP_403_FORBIDDEN)

            attendance_logs = Attendance.objects.filter(event=event).order_by('-timestamp')
            
            total_registered = Registration.objects.filter(event=event).count()
            checked_in = attendance_logs.filter(validation_status='SUCCESS').values('user').distinct().count()
            failed_attempts = attendance_logs.exclude(validation_status='SUCCESS').count()
            
            logs_data = []
            for log in attendance_logs[:100]:  # Limit to 100 latest
                logs_data.append({
                    'user': log.user.username,
                    'user_full_name': log.user.get_full_name() or log.user.username,
                    'timestamp': log.timestamp.isoformat(),
                    'status': log.validation_status,
                    'latitude': log.latitude,
                    'longitude': log.longitude,
                    'ip_address': log.ip_address,
                })

            return Response({
                "total_registered": total_registered,
                "checked_in": checked_in,
                "failed_attempts": failed_attempts,
                "logs": logs_data,
            })
        except Event.DoesNotExist:
            return Response({"error": "Event not found"}, status=status.HTTP_404_NOT_FOUND)

class FraudDetectionView(views.APIView):
    """Detect suspicious patterns in attendance"""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, event_id):
        try:
            event = Event.objects.get(id=event_id)

            if request.user.role == 'ORGANIZER' and event.organizer != request.user:
                return Response({"error": "Unauthorized"}, status=status.HTTP_403_FORBIDDEN)

            # Find users with multiple failed attempts
            from django.db.models import Q
            suspicious = []

            # Multiple IP attempts
            multi_ip_users = (
                Attendance.objects.filter(event=event)
                .values('user__username')
                .annotate(ip_count=Count('ip_address', distinct=True))
                .filter(ip_count__gt=2)
            )
            for entry in multi_ip_users:
                suspicious.append({
                    'user': entry['user__username'],
                    'reason': f"Multiple IPs detected ({entry['ip_count']} unique IPs)",
                    'severity': 'HIGH' if entry['ip_count'] > 3 else 'MEDIUM',
                })

            # Multiple failed attempts
            multi_fail_users = (
                Attendance.objects.filter(event=event)
                .exclude(validation_status='SUCCESS')
                .values('user__username')
                .annotate(fail_count=Count('id'))
                .filter(fail_count__gt=3)
            )
            for entry in multi_fail_users:
                suspicious.append({
                    'user': entry['user__username'],
                    'reason': f"Multiple failed attempts ({entry['fail_count']} failures)",
                    'severity': 'HIGH' if entry['fail_count'] > 5 else 'MEDIUM',
                })

            # Location spoofing patterns (rapid changes in location)
            from itertools import groupby
            users_with_attendance = Attendance.objects.filter(event=event).values_list('user', flat=True).distinct()
            for user_id in users_with_attendance:
                user_logs = Attendance.objects.filter(event=event, user_id=user_id).order_by('timestamp')
                prev_log = None
                for log in user_logs:
                    if prev_log:
                        time_diff = (log.timestamp - prev_log.timestamp).total_seconds()
                        if time_diff < 60 and time_diff > 0:  # Less than 1 minute apart
                            dist = calculate_distance(prev_log.latitude, prev_log.longitude, log.latitude, log.longitude)
                            if dist > 1000:  # More than 1km movement in under 1 minute
                                suspicious.append({
                                    'user': log.user.username,
                                    'reason': f"Possible location spoofing (moved {dist:.0f}m in {time_diff:.0f}s)",
                                    'severity': 'CRITICAL',
                                })
                    prev_log = log

            return Response({"suspicious_users": suspicious})
        except Event.DoesNotExist:
            return Response({"error": "Event not found"}, status=status.HTTP_404_NOT_FOUND)
