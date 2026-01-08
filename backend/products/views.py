"""
Products App - Views
Product CRUD, Stock Operations, Dashboard Stats
"""
from rest_framework import viewsets, status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework.decorators import action
from django.db.models import Sum, Count, Q
from django.db.models.functions import TruncDate
from django.utils import timezone
from datetime import timedelta

from .models import Product, StockLog, Category
from .serializers import (
    ProductSerializer, ProductCreateSerializer, StockLogSerializer,
    StockOperationSerializer, CategorySerializer, BarcodeCheckSerializer
)


class CategoryViewSet(viewsets.ModelViewSet):
    """
    CRUD for Product Categories
    """
    queryset = Category.objects.all()
    serializer_class = CategorySerializer
    permission_classes = [IsAuthenticated]


class ProductViewSet(viewsets.ModelViewSet):
    """
    CRUD for Products
    GET /api/products/ - List all products
    POST /api/products/ - Create new product
    GET /api/products/{id}/ - Get product detail
    PUT/PATCH /api/products/{id}/ - Update product
    DELETE /api/products/{id}/ - Delete product
    """
    queryset = Product.objects.select_related('category', 'created_by').all()
    permission_classes = [IsAuthenticated]

    def get_serializer_class(self):
        if self.action in ['create']:
            return ProductCreateSerializer
        return ProductSerializer

    def get_queryset(self):
        queryset = super().get_queryset()
        
        # Filter by category
        category = self.request.query_params.get('category')
        if category:
            queryset = queryset.filter(category_id=category)
        
        # Filter by low stock
        low_stock = self.request.query_params.get('low_stock')
        if low_stock == 'true':
            queryset = queryset.filter(stock__lte=models.F('min_stock_level'))
        
        # Search by name or barcode
        search = self.request.query_params.get('search')
        if search:
            queryset = queryset.filter(
                Q(name__icontains=search) | Q(barcode__icontains=search)
            )
        
        return queryset

    @action(detail=False, methods=['get'])
    def low_stock(self, request):
        """Get products with low stock levels"""
        products = self.get_queryset().filter(stock__lte=models.F('min_stock_level'))
        serializer = ProductSerializer(products, many=True)
        return Response(serializer.data)


class BarcodeCheckView(APIView):
    """
    Check if barcode exists in database
    POST /api/barcode/check/
    Returns product if found, or indicates new product needed
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = BarcodeCheckSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        barcode = serializer.validated_data['barcode']
        
        try:
            product = Product.objects.get(barcode=barcode)
            return Response({
                'found': True,
                'product': ProductSerializer(product).data
            })
        except Product.DoesNotExist:
            return Response({
                'found': False,
                'barcode': barcode,
                'message': 'Ürün bulunamadı. Yeni ürün ekleyebilirsiniz.'
            })


class StockOperationView(APIView):
    """
    Perform stock IN/OUT operations
    POST /api/stock/operation/
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = StockOperationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        product = serializer.validated_data['product']
        action = serializer.validated_data['action']
        quantity = serializer.validated_data['quantity']
        notes = serializer.validated_data.get('notes', '')
        
        # Store previous stock
        stock_before = product.stock
        
        # Update stock
        if action == StockLog.ActionType.IN:
            product.stock += quantity
        else:  # OUT
            product.stock -= quantity
        
        product.save()
        
        # Create log entry
        log = StockLog.objects.create(
            product=product,
            user=request.user,
            action=action,
            quantity=quantity,
            stock_before=stock_before,
            stock_after=product.stock,
            notes=notes
        )
        
        return Response({
            'success': True,
            'message': f"Stok {'girişi' if action == 'IN' else 'çıkışı'} başarılı.",
            'log': StockLogSerializer(log).data,
            'product': ProductSerializer(product).data
        })


class StockLogListView(generics.ListAPIView):
    """
    List stock movements with filtering
    GET /api/stock/logs/
    """
    serializer_class = StockLogSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        queryset = StockLog.objects.select_related('product', 'user').all()
        
        # Filter by product
        product_id = self.request.query_params.get('product')
        if product_id:
            queryset = queryset.filter(product_id=product_id)
        
        # Filter by action type
        action = self.request.query_params.get('action')
        if action in ['IN', 'OUT']:
            queryset = queryset.filter(action=action)
        
        # Filter by date range
        start_date = self.request.query_params.get('start_date')
        end_date = self.request.query_params.get('end_date')
        if start_date:
            queryset = queryset.filter(timestamp__date__gte=start_date)
        if end_date:
            queryset = queryset.filter(timestamp__date__lte=end_date)
        
        return queryset


class DashboardStatsView(APIView):
    """
    Get dashboard statistics
    GET /api/dashboard/stats/
    """
    permission_classes = [IsAuthenticated]

    def get(self, request):
        today = timezone.now().date()
        week_ago = today - timedelta(days=7)
        
        # Total counts
        total_products = Product.objects.count()
        total_categories = Category.objects.count()
        
        # Low stock products
        low_stock_products = Product.objects.filter(
            stock__lte=models.F('min_stock_level')
        ).count()
        
        # Total stock value
        total_stock_value = Product.objects.aggregate(
            total=Sum(models.F('stock') * models.F('price'))
        )['total'] or 0
        
        # Today's operations
        today_logs = StockLog.objects.filter(timestamp__date=today)
        today_in = today_logs.filter(action='IN').aggregate(
            total=Sum('quantity')
        )['total'] or 0
        today_out = today_logs.filter(action='OUT').aggregate(
            total=Sum('quantity')
        )['total'] or 0
        
        # Weekly stats
        weekly_logs = StockLog.objects.filter(
            timestamp__date__gte=week_ago
        ).annotate(
            date=TruncDate('timestamp')
        ).values('date', 'action').annotate(
            total=Sum('quantity')
        ).order_by('date')
        
        # Format weekly data for charts
        weekly_data = {}
        for log in weekly_logs:
            date_str = log['date'].isoformat()
            if date_str not in weekly_data:
                weekly_data[date_str] = {'in': 0, 'out': 0}
            weekly_data[date_str][log['action'].lower()] = log['total']
        
        # Recent logs
        recent_logs = StockLog.objects.select_related('product', 'user')[:10]
        
        return Response({
            'total_products': total_products,
            'total_categories': total_categories,
            'low_stock_count': low_stock_products,
            'total_stock_value': float(total_stock_value),
            'today': {
                'in': today_in,
                'out': today_out
            },
            'weekly_data': weekly_data,
            'recent_logs': StockLogSerializer(recent_logs, many=True).data
        })
