"""
Products App - URL Configuration
"""
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    CategoryViewSet, ProductViewSet, BarcodeCheckView,
    StockOperationView, StockLogListView, DashboardStatsView
)

router = DefaultRouter()
router.register(r'categories', CategoryViewSet, basename='category')
router.register(r'products', ProductViewSet, basename='product')

urlpatterns = [
    path('', include(router.urls)),
    path('barcode/check/', BarcodeCheckView.as_view(), name='barcode-check'),
    path('stock/operation/', StockOperationView.as_view(), name='stock-operation'),
    path('stock/logs/', StockLogListView.as_view(), name='stock-logs'),
    path('dashboard/stats/', DashboardStatsView.as_view(), name='dashboard-stats'),
]
