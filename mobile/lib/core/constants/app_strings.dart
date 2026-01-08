/// Application-wide string constants
library;

class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Stok Takip';

  // Auth
  static const String login = 'Giriş Yap';
  static const String logout = 'Çıkış Yap';
  static const String username = 'Kullanıcı Adı';
  static const String password = 'Şifre';
  static const String loginError = 'Giriş yapılamadı';

  // Dashboard
  static const String dashboard = 'Ana Sayfa';
  static const String totalProducts = 'Toplam Ürün';
  static const String lowStock = 'Düşük Stok';
  static const String todayIn = 'Bugün Giriş';
  static const String todayOut = 'Bugün Çıkış';

  // Products
  static const String products = 'Ürünler';
  static const String addProduct = 'Ürün Ekle';
  static const String editProduct = 'Ürün Düzenle';
  static const String productName = 'Ürün Adı';
  static const String barcode = 'Barkod';
  static const String category = 'Kategori';
  static const String stock = 'Stok';
  static const String price = 'Fiyat';

  // Stock Operations
  static const String stockIn = 'Stok Girişi';
  static const String stockOut = 'Stok Çıkışı';
  static const String quantity = 'Miktar';
  static const String notes = 'Notlar';

  // Scanner
  static const String scanBarcode = 'Barkod Tara';
  static const String scanning = 'Taranıyor...';
  static const String productFound = 'Ürün Bulundu';
  static const String productNotFound = 'Ürün Bulunamadı';

  // Errors
  static const String errorOccurred = 'Bir hata oluştu';
  static const String networkError = 'Bağlantı hatası';
  static const String insufficientStock = 'Yetersiz stok';

  // Actions
  static const String save = 'Kaydet';
  static const String cancel = 'İptal';
  static const String delete = 'Sil';
  static const String confirm = 'Onayla';
}
