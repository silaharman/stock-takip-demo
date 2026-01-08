"""
Users App - Custom User Model
Handles user authentication and role-based access (Admin / Staff)
"""
from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    """
    Custom User model with role-based access control.
    Roles: ADMIN (full access), STAFF (limited access)
    """
    class Role(models.TextChoices):
        ADMIN = 'ADMIN', 'Yönetici'
        STAFF = 'STAFF', 'Personel'
    
    role = models.CharField(
        max_length=10,
        choices=Role.choices,
        default=Role.STAFF,
        verbose_name='Rol'
    )
    phone = models.CharField(max_length=20, blank=True, null=True, verbose_name='Telefon')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')

    class Meta:
        verbose_name = 'Kullanıcı'
        verbose_name_plural = 'Kullanıcılar'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.username} ({self.get_role_display()})"

    @property
    def is_admin(self):
        """Check if user has admin role"""
        return self.role == self.Role.ADMIN
