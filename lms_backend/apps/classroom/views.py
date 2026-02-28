from rest_framework import viewsets, status, permissions
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Subject, Post, Assignment, AssignmentSubmission
from .serializers import SubjectSerializer, PostSerializer, AssignmentSerializer, AssignmentSubmissionSerializer
from django.shortcuts import get_object_or_404

class SubjectViewSet(viewsets.ModelViewSet):
    queryset = Subject.objects.all()
    serializer_class = SubjectSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        if user.user_type == 'teacher':
             return Subject.objects.filter(teacher=user) | Subject.objects.filter(students=user)
        return Subject.objects.filter(students=user)

    def perform_create(self, serializer):
        if self.request.user.user_type != 'teacher':
             raise permissions.PermissionDenied("Only teachers can create subjects.")
        serializer.save(teacher=self.request.user)

    def perform_destroy(self, instance):
        if self.request.user.user_type != 'teacher' or instance.teacher != self.request.user:
             raise permissions.PermissionDenied("Only the teacher who created the subject can delete it.")
        instance.delete()

    @action(detail=False, methods=['post'])
    def join(self, request):
        code = request.data.get('code')
        if not code:
            return Response({'error': 'Code is required'}, status=status.HTTP_400_BAD_REQUEST)
        
        subject = get_object_or_404(Subject, code=code)
        
        if subject.teacher == request.user:
             return Response({'error': 'Teachers cannot join their own subjects as students'}, status=status.HTTP_400_BAD_REQUEST)

        if subject.students.filter(id=request.user.id).exists():
            return Response({'message': 'Already joined'}, status=status.HTTP_200_OK)
        
        subject.students.add(request.user)
        return Response({'message': 'Successfully joined subject', 'id': subject.id}, status=status.HTTP_200_OK)

    @action(detail=True, methods=['post'])
    def leave(self, request, pk=None):
        subject = self.get_object()
        if subject.teacher == request.user:
            return Response({'error': 'Teachers cannot leave their own subjects. Delete the subject instead.'}, status=status.HTTP_400_BAD_REQUEST)
        
        if not subject.students.filter(id=request.user.id).exists():
             return Response({'error': 'You are not joined to this subject'}, status=status.HTTP_400_BAD_REQUEST)

        subject.students.remove(request.user)
        return Response({'message': 'Successfully left subject'}, status=status.HTTP_200_OK)

class PostViewSet(viewsets.ModelViewSet):
    queryset = Post.objects.all()
    serializer_class = PostSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Only show posts for subjects the user is part of
        user = self.request.user
        return Post.objects.filter(subject__students=user) | Post.objects.filter(subject__teacher=user)

    def perform_create(self, serializer):
        if self.request.user.user_type != 'teacher':
             raise permissions.PermissionDenied("Only teachers can create posts.")
        
        subject = serializer.validated_data['subject']
        if subject.teacher != self.request.user:
            raise permissions.PermissionDenied("You can only post in subjects you teach.")
            
        serializer.save(author=self.request.user)


class AssignmentViewSet(viewsets.ModelViewSet):
    serializer_class = AssignmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        # Base queryset: assignments in subjects the user belongs to
        if user.user_type == 'teacher':
            qs = Assignment.objects.filter(subject__teacher=user)
        else:
            qs = Assignment.objects.filter(subject__students=user)

        # Optional filter by subject id
        subject_id = self.request.query_params.get('subject')
        if subject_id:
            qs = qs.filter(subject_id=subject_id)

        return qs

    def perform_create(self, serializer):
        if self.request.user.user_type != 'teacher':
            raise permissions.PermissionDenied("Only teachers can create assignments.")
        subject = serializer.validated_data['subject']
        if subject.teacher != self.request.user:
            raise permissions.PermissionDenied("You can only create assignments for subjects you teach.")
        serializer.save(created_by=self.request.user)

    def perform_destroy(self, instance):
        if instance.created_by != self.request.user:
            raise permissions.PermissionDenied("Only the teacher who created this assignment can delete it.")
        instance.delete()

    @action(detail=True, methods=['get'])
    def submissions(self, request, pk=None):
        """Teacher endpoint to list all student submissions for an assignment."""
        assignment = self.get_object()
        if request.user.user_type != 'teacher' or assignment.subject.teacher != request.user:
            return Response({'error': 'Permission denied.'}, status=status.HTTP_403_FORBIDDEN)
        subs = assignment.submissions.all()
        serializer = AssignmentSubmissionSerializer(subs, many=True, context={'request': request})
        return Response(serializer.data)


class AssignmentSubmissionViewSet(viewsets.ModelViewSet):
    serializer_class = AssignmentSubmissionSerializer
    permission_classes = [permissions.IsAuthenticated]
    http_method_names = ['get', 'post', 'delete', 'head', 'options']

    def get_queryset(self):
        user = self.request.user
        if user.user_type == 'teacher':
            # Teachers see all submissions for their subjects' assignments
            return AssignmentSubmission.objects.filter(assignment__subject__teacher=user)
        else:
            # Students see only their own submissions
            qs = AssignmentSubmission.objects.filter(student=user)
            assignment_id = self.request.query_params.get('assignment')
            if assignment_id:
                qs = qs.filter(assignment_id=assignment_id)
            return qs

    def perform_create(self, serializer):
        if self.request.user.user_type == 'teacher':
            raise permissions.PermissionDenied("Teachers cannot submit assignments.")
        assignment = serializer.validated_data['assignment']
        # Check student is enrolled in the subject
        if not assignment.subject.students.filter(id=self.request.user.id).exists():
            raise permissions.PermissionDenied("You are not enrolled in this subject.")
        # Check duplicate submission
        if AssignmentSubmission.objects.filter(assignment=assignment, student=self.request.user).exists():
            raise permissions.PermissionDenied("You have already submitted this assignment.")
        serializer.save(student=self.request.user)
