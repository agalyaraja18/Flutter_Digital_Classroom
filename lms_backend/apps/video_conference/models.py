from django.db import models
from apps.authentication.models import User
from apps.classroom.models import Subject
import uuid

class VideoConference(models.Model):
    subject = models.ForeignKey(Subject, on_delete=models.CASCADE, related_name='video_conferences')
    title = models.CharField(max_length=255)
    room_name = models.CharField(max_length=100, unique=True)
    host = models.ForeignKey(User, on_delete=models.CASCADE, related_name='hosted_conferences')
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def save(self, *args, **kwargs):
        if not self.room_name:
            # Generate a unique room name for Jitsi
            self.room_name = f"LMS_{uuid.uuid4().hex[:12].upper()}"
        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.title} - {self.subject.name} ({'Active' if self.is_active else 'Ended'})"
