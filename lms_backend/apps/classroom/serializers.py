from rest_framework import serializers
from .models import Subject, Post, Assignment, AssignmentSubmission
from apps.authentication.models import User

class SimpleUserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id', 'username', 'first_name', 'last_name', 'user_type']

class PostSerializer(serializers.ModelSerializer):
    author_details = SimpleUserSerializer(source='author', read_only=True)
    
    class Meta:
        model = Post
        fields = ['id', 'subject', 'author', 'author_details', 'content', 'file', 'created_at']
        read_only_fields = ['author', 'created_at']

class SubjectSerializer(serializers.ModelSerializer):
    teacher_details = SimpleUserSerializer(source='teacher', read_only=True)
    is_joined = serializers.SerializerMethodField()
    posts = PostSerializer(many=True, read_only=True)

    class Meta:
        model = Subject
        fields = ['id', 'name', 'code', 'description', 'teacher', 'teacher_details', 'students', 'created_at', 'is_joined', 'posts']
        read_only_fields = ['code', 'teacher', 'students', 'created_at']

    def get_is_joined(self, obj):
        user = self.context['request'].user
        if user.is_authenticated:
            return obj.students.filter(id=user.id).exists()
        return False

class AssignmentSubmissionSerializer(serializers.ModelSerializer):
    student_details = SimpleUserSerializer(source='student', read_only=True)

    class Meta:
        model = AssignmentSubmission
        fields = ['id', 'assignment', 'student', 'student_details', 'pdf_file', 'notes', 'submitted_at']
        read_only_fields = ['student', 'submitted_at']

class AssignmentSerializer(serializers.ModelSerializer):
    created_by_details = SimpleUserSerializer(source='created_by', read_only=True)
    submission_count = serializers.SerializerMethodField()
    my_submission = serializers.SerializerMethodField()

    class Meta:
        model = Assignment
        fields = [
            'id', 'subject', 'created_by', 'created_by_details',
            'title', 'description', 'due_date', 'due_time',
            'created_at', 'submission_count', 'my_submission'
        ]
        read_only_fields = ['created_by', 'created_at']

    def get_submission_count(self, obj):
        return obj.submissions.count()

    def get_my_submission(self, obj):
        user = self.context['request'].user
        if not user.is_authenticated:
            return None
        try:
            sub = obj.submissions.get(student=user)
            return AssignmentSubmissionSerializer(sub, context=self.context).data
        except AssignmentSubmission.DoesNotExist:
            return None
