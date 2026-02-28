from django.db import models
from rest_framework import viewsets, status, permissions
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import VideoConference
from .serializers import VideoConferenceSerializer
from apps.classroom.models import Subject

class VideoConferenceViewSet(viewsets.ModelViewSet):
    queryset = VideoConference.objects.all()
    serializer_class = VideoConferenceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        # Show only active conferences for subjects the user is part of
        # Or all conferences if they are the teacher
        if user.user_type == 'teacher':
            return VideoConference.objects.filter(
                models.Q(subject__teacher=user) | models.Q(subject__students=user),
                is_active=True
            ).distinct()
        return VideoConference.objects.filter(
            subject__students=user,
            is_active=True
        ).distinct()

    def perform_create(self, serializer):
        if self.request.user.user_type != 'teacher':
            raise permissions.PermissionDenied("Only teachers can start video conferences.")
        
        subject_id = self.request.data.get('subject')
        subject = Subject.objects.get(id=subject_id)
        
        if subject.teacher != self.request.user:
            raise permissions.PermissionDenied("You can only start conferences for subjects you teach.")
            
        serializer.save(host=self.request.user)

    @action(detail=True, methods=['post'])
    def end(self, request, pk=None):
        conference = self.get_object()
        if conference.host != request.user:
            return Response(
                {"error": "Only the host can end the conference."},
                status=status.HTTP_403_FORBIDDEN
            )
        
        conference.is_active = False
        conference.save()
        return Response({"message": "Conference ended successfully."}, status=status.HTTP_200_OK)

# Need to fix the Q import in views.py
