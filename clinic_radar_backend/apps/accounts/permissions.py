from rest_framework.permissions import SAFE_METHODS, BasePermission

from .models import Role


class HasRole(BasePermission):
    roles = ()

    def has_permission(self, request, view):
        user = request.user
        return bool(user and user.is_authenticated and user.role in self.roles)


class IsStoreManager(HasRole):
    roles = (Role.STORE_MANAGER,)


class IsPharmacist(HasRole):
    roles = (Role.PHARMACIST,)


class IsAdmin(HasRole):
    roles = (Role.ADMIN,)


class IsDistrictReader(HasRole):
    roles = (Role.PHARMACIST, Role.HEALTH_OFFICER, Role.ADMIN)


class IsStaff(HasRole):
    roles = tuple(Role.values)


class PharmacistOrReadOnly(BasePermission):
    def has_permission(self, request, view):
        if request.method in SAFE_METHODS:
            return IsDistrictReader().has_permission(request, view)
        return IsPharmacist().has_permission(request, view)
