class AppConstants {
  AppConstants._();

  static const appName = 'Khaleedurl Conglomerate';
  static const currencySymbol = '₦'; // Naira — change as needed
  static const defaultLowStockThreshold = 5;

  static const productCategories = [
    'Phone',
    'Accessory',
    'Tablet',
    'Smartwatch',
    'Laptop',
    'Other',
  ];

  static const popularBrands = [
    'Apple',
    'Samsung',
    'Tecno',
    'Infinix',
    'Itel',
    'Xiaomi',
    'OnePlus',
    'Google',
    'Nokia',
    'Huawei',
    'Other',
  ];

  // Settings keys (for SharedPreferences if added later)
  static const keyStoreName = 'store_name';
  static const keyStoreAddress = 'store_address';
  static const keyStorePhone = 'store_phone';
  static const keyStoreEmail = 'store_email';
  static const keyLowStockThreshold = 'low_stock_threshold';
}
