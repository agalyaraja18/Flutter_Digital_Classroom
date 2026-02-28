from django.db import models
from apps.authentication.models import User

class TimetableEntry(models.Model):
    DAYS_OF_WEEK = (
        ('Monday', 'Monday'),
        ('Tuesday', 'Tuesday'),
        ('Wednesday', 'Wednesday'),
        ('Thursday', 'Thursday'),
        ('Friday', 'Friday'),
        ('Saturday', 'Saturday'),
        ('Sunday', 'Sunday'),
    )

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='timetable_entries')
    day_of_week = models.CharField(max_length=10, choices=DAYS_OF_WEEK)
    start_time = models.TimeField()
    end_time = models.TimeField()
    subject = models.CharField(max_length=100)
    room = models.CharField(max_length=50, blank=True)
    color = models.CharField(max_length=7, default='#2196F3') # Hex color
    department = models.CharField(max_length=100, default='General')
    section = models.CharField(max_length=50, default='A')
    semester = models.CharField(max_length=50, default='1') # Representing Year/Semester

    class Meta:
        ordering = ['day_of_week', 'start_time']

    def __str__(self):
        return f"{self.subject} on {self.day_of_week} ({self.start_time}-{self.end_time})"
