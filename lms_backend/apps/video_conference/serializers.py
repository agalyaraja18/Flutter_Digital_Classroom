from rest_framework import serializers
from .models import VideoConference

class VideoConferenceSerializer(serializers.ModelSerializer):
    subject_name = serializers.ReadOnlyField(source='subject.name')
    host_name = serializers.ReadOnlyField(source='host.username')

    class Meta:
        model = VideoConference
        fields = [
            'id', 'subject', 'subject_name', 'title', 
            'room_name', 'host', 'host_name', 
            'is_active', 'created_at'
        ]
        read_only_fields = ['room_name', 'host', 'is_active', 'created_at']
