from rest_framework import serializers
from .models import TimetableEntry

class TimetableEntrySerializer(serializers.ModelSerializer):
    class Meta:
        model = TimetableEntry
        fields = ['id', 'day_of_week', 'start_time', 'end_time', 'subject', 'room', 'color', 'department', 'section', 'semester']
        read_only_fields = ['user']
