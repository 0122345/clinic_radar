from django.urls import path

from .views import LoginView, LogoutView, MeView, VerifyView

urlpatterns = [
    path("login/", LoginView.as_view()),
    path("verify/", VerifyView.as_view()),
    path("me/", MeView.as_view()),
    path("logout/", LogoutView.as_view()),
]
