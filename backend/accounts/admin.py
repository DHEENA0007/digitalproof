from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth.models import Group  # Import Group
from .models import User, OrganizerProfile, RegistrantProfile

# Unregister Group as it is a common usagefeature
admin.site.unregister(Group)

class CustomUserAdmin(UserAdmin):
    list_display = ('username', 'email', 'role', 'is_staff')
    list_filter = ('role', 'is_staff', 'is_superuser', 'is_active', 'groups')
    fieldsets = UserAdmin.fieldsets + (
        (None, {'fields': ('role',)}),
    )
    add_fieldsets = UserAdmin.add_fieldsets + (
        (None, {'fields': ('role',)}),
    )

class OrganizerProfileAdmin(admin.ModelAdmin):
    list_display = ('organization_name', 'official_email', 'is_approved', 'user')
    list_filter = ('is_approved',)
    search_fields = ('organization_name', 'official_email', 'user__username')
    list_editable = ('is_approved',)
    actions = ['approve_organizations']

    def approve_organizations(self, request, queryset):
        rows_updated = queryset.update(is_approved=True)
        self.message_user(request, f"{rows_updated} organization(s) successfully approved.")
    approve_organizations.short_description = "Approve selected organizations"

class RegistrantProfileAdmin(admin.ModelAdmin):
    list_display = ('user', 'institution', 'phone')
    search_fields = ('user__username', 'institution', 'phone')

admin.site.register(User, CustomUserAdmin)
admin.site.register(OrganizerProfile, OrganizerProfileAdmin)
admin.site.register(RegistrantProfile, RegistrantProfileAdmin)

admin.site.site_header = "DigitalProof Admin"
admin.site.site_title = "DigitalProof Admin Portal"
admin.site.index_title = "Welcome to DigitalProof Admin Portal"
