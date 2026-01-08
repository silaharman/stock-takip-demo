"""
Products App - Serializers
"""
from rest_framework import serializers
from .models import Product, StockLog, Category


class CategorySerializer(serializers.ModelSerializer):
    """Category serializer"""
    product_count = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = ['id', 'name', 'description', 'product_count']

    def get_product_count(self, obj):
        return obj.products.count()


class ProductSerializer(serializers.ModelSerializer):
    """Product serializer for list/detail views"""
    category_name = serializers.CharField(source='category.name', read_only=True)
    is_low_stock = serializers.BooleanField(read_only=True)
    stock_value = serializers.DecimalField(max_digits=12, decimal_places=2, read_only=True)

    class Meta:
        model = Product
        fields = [
            'id', 'name', 'barcode', 'category', 'category_name',
            'stock', 'price', 'description', 'min_stock_level',
            'is_low_stock', 'stock_value', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at', 'stock_value']

    def validate_barcode(self, value):
        """Ensure barcode is unique"""
        instance = self.instance
        if Product.objects.filter(barcode=value).exclude(pk=instance.pk if instance else None).exists():
            raise serializers.ValidationError('Bu barkod zaten kayıtlı.')
        return value


class ProductCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating products"""
    class Meta:
        model = Product
        fields = ['name', 'barcode', 'category', 'stock', 'price', 'description', 'min_stock_level']

    def validate_barcode(self, value):
        if Product.objects.filter(barcode=value).exists():
            raise serializers.ValidationError('Bu barkod zaten kayıtlı.')
        return value

    def create(self, validated_data):
        validated_data['created_by'] = self.context['request'].user
        return super().create(validated_data)


class StockLogSerializer(serializers.ModelSerializer):
    """StockLog serializer for viewing stock movements"""
    product_name = serializers.CharField(source='product.name', read_only=True)
    product_barcode = serializers.CharField(source='product.barcode', read_only=True)
    user_name = serializers.CharField(source='user.username', read_only=True)
    action_display = serializers.CharField(source='get_action_display', read_only=True)

    class Meta:
        model = StockLog
        fields = [
            'id', 'product', 'product_name', 'product_barcode',
            'user', 'user_name', 'action', 'action_display',
            'quantity', 'stock_before', 'stock_after', 'notes', 'timestamp'
        ]
        read_only_fields = ['id', 'timestamp', 'stock_before', 'stock_after']


class StockOperationSerializer(serializers.Serializer):
    """Serializer for stock IN/OUT operations"""
    barcode = serializers.CharField(max_length=100)
    action = serializers.ChoiceField(choices=StockLog.ActionType.choices)
    quantity = serializers.IntegerField(min_value=1)
    notes = serializers.CharField(required=False, allow_blank=True)

    def validate(self, attrs):
        barcode = attrs.get('barcode')
        action = attrs.get('action')
        quantity = attrs.get('quantity')

        try:
            product = Product.objects.get(barcode=barcode)
        except Product.DoesNotExist:
            raise serializers.ValidationError({'barcode': 'Ürün bulunamadı.'})

        # Check for negative stock on OUT operation
        if action == StockLog.ActionType.OUT and product.stock < quantity:
            raise serializers.ValidationError({
                'quantity': f'Yetersiz stok. Mevcut stok: {product.stock}'
            })

        attrs['product'] = product
        return attrs


class BarcodeCheckSerializer(serializers.Serializer):
    """Serializer for barcode lookup"""
    barcode = serializers.CharField(max_length=100)
