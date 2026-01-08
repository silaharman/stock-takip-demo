"""
Products App - Admin Configuration
"""
from django.contrib import admin
from .models import Product, StockLog, Category


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'description', 'created_at']
    search_fields = ['name']


@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = ['name', 'barcode', 'category', 'stock', 'price', 'is_low_stock', 'created_at']
    list_filter = ['category', 'created_at']
    search_fields = ['name', 'barcode']
    readonly_fields = ['created_at', 'updated_at', 'created_by']
    ordering = ['-created_at']

    def save_model(self, request, obj, form, change):
        if not change:
            obj.created_by = request.user
        super().save_model(request, obj, form, change)


@admin.register(StockLog)
class StockLogAdmin(admin.ModelAdmin):
    list_display = ['product', 'action', 'quantity', 'user', 'timestamp']
    list_filter = ['action', 'timestamp']
    search_fields = ['product__name', 'product__barcode']
    readonly_fields = ['product', 'user', 'action', 'quantity', 'stock_before', 'stock_after', 'timestamp']
    ordering = ['-timestamp']

    def has_add_permission(self, request):
        return False  # Logs should only be created via API

    def has_change_permission(self, request, obj=None):
        return False
