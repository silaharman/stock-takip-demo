"""
Products App - Models
Product and StockLog models for inventory management
"""
from django.db import models
from django.conf import settings
from django.core.validators import MinValueValidator
from decimal import Decimal


class Category(models.Model):
    """Product category for organization"""
    name = models.CharField(max_length=100, unique=True, verbose_name='Kategori Adı')
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'Kategori'
        verbose_name_plural = 'Kategoriler'
        ordering = ['name']

    def __str__(self):
        return self.name


class Product(models.Model):
    """
    Product model for inventory items
    Each product has a unique barcode/QR code for scanning
    """
    name = models.CharField(max_length=255, verbose_name='Ürün Adı')
    barcode = models.CharField(
        max_length=100, 
        unique=True, 
        verbose_name='Barkod/QR Kodu',
        help_text='Benzersiz barkod veya QR kodu'
    )
    category = models.ForeignKey(
        Category, 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True,
        related_name='products',
        verbose_name='Kategori'
    )
    stock = models.IntegerField(
        default=0, 
        validators=[MinValueValidator(0)],
        verbose_name='Stok Miktarı'
    )
    price = models.DecimalField(
        max_digits=10, 
        decimal_places=2, 
        default=Decimal('0.00'),
        validators=[MinValueValidator(Decimal('0.00'))],
        verbose_name='Birim Fiyat'
    )
    description = models.TextField(blank=True, null=True, verbose_name='Açıklama')
    min_stock_level = models.IntegerField(
        default=10, 
        verbose_name='Minimum Stok Seviyesi',
        help_text='Bu seviyenin altına düşünce uyarı verilir'
    )
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='Oluşturulma Tarihi')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='Güncellenme Tarihi')
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        related_name='created_products',
        verbose_name='Oluşturan'
    )

    class Meta:
        verbose_name = 'Ürün'
        verbose_name_plural = 'Ürünler'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.name} ({self.barcode})"

    @property
    def is_low_stock(self):
        """Check if stock is below minimum level"""
        return self.stock <= self.min_stock_level

    @property
    def stock_value(self):
        """Calculate total value of stock"""
        return self.stock * self.price


class StockLog(models.Model):
    """
    Stock movement log - tracks all IN/OUT operations
    Provides complete audit trail for inventory changes
    """
    class ActionType(models.TextChoices):
        IN = 'IN', 'Giriş'
        OUT = 'OUT', 'Çıkış'

    product = models.ForeignKey(
        Product,
        on_delete=models.CASCADE,
        related_name='stock_logs',
        verbose_name='Ürün'
    )
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        related_name='stock_operations',
        verbose_name='İşlemi Yapan'
    )
    action = models.CharField(
        max_length=3,
        choices=ActionType.choices,
        verbose_name='İşlem Tipi'
    )
    quantity = models.PositiveIntegerField(verbose_name='Miktar')
    stock_before = models.IntegerField(verbose_name='Önceki Stok')
    stock_after = models.IntegerField(verbose_name='Sonraki Stok')
    notes = models.TextField(blank=True, null=True, verbose_name='Notlar')
    timestamp = models.DateTimeField(auto_now_add=True, verbose_name='İşlem Zamanı')

    class Meta:
        verbose_name = 'Stok Hareketi'
        verbose_name_plural = 'Stok Hareketleri'
        ordering = ['-timestamp']

    def __str__(self):
        return f"{self.product.name} - {self.get_action_display()} ({self.quantity})"
