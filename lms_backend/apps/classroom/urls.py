from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import SubjectViewSet, PostViewSet, AssignmentViewSet, AssignmentSubmissionViewSet

router = DefaultRouter()
router.register(r'subjects', SubjectViewSet)
router.register(r'posts', PostViewSet)
router.register(r'assignments', AssignmentViewSet, basename='assignment')
router.register(r'submissions', AssignmentSubmissionViewSet, basename='assignmentsubmission')

urlpatterns = [
    path('', include(router.urls)),
]
