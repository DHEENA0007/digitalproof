from django.contrib import admin
from .models import Event

class EventAdmin(admin.ModelAdmin):
    list_display = ('title', 'organizer', 'event_type', 'start_date', 'end_date', 'validation_mode_display')
    list_filter = ('event_type', 'start_date', 'organizer')
    search_fields = ('title', 'organizer__username', 'organizer__organizer_profile__organization_name')
    readonly_fields = ('organizer', 'dynamic_code', 'code_updated_at')

    def validation_mode_display(self, obj):
        return obj.get_verification_mode_display()
    validation_mode_display.short_description = 'Verification Mode'

admin.site.register(Event, EventAdmin)
# Registration and Attendance are NOT registered, as per user request.
