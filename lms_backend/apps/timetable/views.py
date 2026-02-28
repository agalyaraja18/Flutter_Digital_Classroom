from rest_framework import viewsets, permissions
from .models import TimetableEntry
from .serializers import TimetableEntrySerializer

class TimetableEntryViewSet(viewsets.ModelViewSet):
    serializer_class = TimetableEntrySerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_permissions(self):
        if self.action in ['create', 'update', 'partial_update', 'destroy']:
            # Only allow teachers to modify, or just ensuring user owns the object
            # For now, let's assume IsAuthenticated is base, and we perform additional checks or rely on get_queryset for ownership
            pass 
        return super().get_permissions()

    def get_queryset(self):
        queryset = TimetableEntry.objects.all()
        
        # Filters for students/listing
        department = self.request.query_params.get('department')
        section = self.request.query_params.get('section')
        semester = self.request.query_params.get('semester')
        teacher_id = self.request.query_params.get('teacher_id')
        
        if department and section and semester:
             return queryset.filter(department__iexact=department, section__iexact=section, semester__iexact=semester)
        
        if teacher_id:
            return queryset.filter(user__id=teacher_id)
            
        # Default: user's own timetable (for teachers managing their own)
        # NOTE: For update/destroy, we should strictly ensure it's the user's own.
        # But get_queryset is called for list too. 
        # If action is list, return own.
        return queryset.filter(user=self.request.user)

    def perform_create(self, serializer):
        # Allow creating only if user is teacher? Or just assign to user.
        # Requirement says "Student can able to see... dont have access to change"
        # So we can enforce user_type check here
        if self.request.user.user_type == 'student':
             from rest_framework.exceptions import PermissionDenied
             raise PermissionDenied("Students cannot create timetable entries.")
        serializer.save(user=self.request.user)

    def perform_destroy(self, instance):
        if instance.user != self.request.user:
             from rest_framework.exceptions import PermissionDenied
             raise PermissionDenied("You cannot delete this entry.")
        instance.delete()
        
    def perform_update(self, serializer):
        if serializer.instance.user != self.request.user:
             from rest_framework.exceptions import PermissionDenied
             raise PermissionDenied("You cannot update this entry.")
        serializer.save()


