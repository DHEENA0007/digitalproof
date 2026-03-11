from rest_framework import serializers
from .models import Event, Registration, Attendance

class EventSerializer(serializers.ModelSerializer):
    organizer_name = serializers.ReadOnlyField(source='organizer.username')
    
    class Meta:
        model = Event
        fields = '__all__'
        read_only_fields = ('organizer', 'dynamic_code', 'code_updated_at')

class RegistrationSerializer(serializers.ModelSerializer):
    user_name = serializers.ReadOnlyField(source='user.username')
    event_title = serializers.ReadOnlyField(source='event.title')
    
    class Meta:
        model = Registration
        fields = '__all__'
        read_only_fields = ('user',)

class AttendanceSerializer(serializers.ModelSerializer):
    user_name = serializers.ReadOnlyField(source='user.username')
    
    class Meta:
        model = Attendance
        fields = '__all__'
        read_only_fields = ('user', 'timestamp', 'validation_status')
