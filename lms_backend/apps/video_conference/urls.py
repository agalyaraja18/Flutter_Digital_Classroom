from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import VideoConferenceViewSet

router = DefaultRouter()
router.register(r'conferences', VideoConferenceViewSet)

urlpatterns = [
    path('', include(router.urls)),
]
