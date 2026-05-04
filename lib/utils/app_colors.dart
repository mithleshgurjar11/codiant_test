import 'dart:ui';

class AppColors {
  AppColors._();

  // Base
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1A1A);
  static const Color black87 = Color(0xDD1A1A1A);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color imageBg = Color(0xFFF5F5F5);
  static const Color heroBg = Color(0xFFF0EDE8);
  static const Color tagBg = Color(0xFFF5F5F5);
  static const Color tagText = Color(0xFF757575);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFF9E9E9E);

  // Status
  static const Color inStock = Color(0xFF2E7D32);
  static const Color inStockBg = Color(0xFFE8F5E9);
  static const Color lowStock = Color(0xFFE65100);
  static const Color lowStockBg = Color(0xFFFFF3E0);
  static const Color outOfStockText = Color(0xFF757575);
  static const Color outOfStockBorder = Color(0xFFBDBDBD);
  static const Color soldOutBg = Color(0xFF616161);

  // Discount / Sale
  static const Color discountBg = Color(0xFFD32F2F);
  static const Color discountText = Color(0xFFFFFFFF);

  // Rating stars
  static const Color star = Color(0xFFFFC107);

  // Wishlist / Favorite
  static const Color favorite = Color(0xFFE53935);

  // Cart button
  static const Color cartBtn = Color(0xFF1A1A1A);
  static const Color cartBtnText = Color(0xFFFFFFFF);

  // Snackbar
  static const Color snackbarSuccess = Color(0xFF2E7D32);

  // Policy icons
  static const Color policyShipping = Color(0xFF1565C0);
  static const Color policyWarranty = Color(0xFF2E7D32);
  static const Color policyNoReturn = Color(0xFFD32F2F);

  // Review avatar backgrounds
  static const List<Color> avatarColors = [
    Color(0xFFBBDEFB),
    Color(0xFFC8E6C9),
    Color(0xFFFFE0B2),
    Color(0xFFE1BEE7),
  ];

  // Border
  static const Color inputBorder = Color(0xFFBDBDBD);
  static const Color selectedThumb = Color(0xFF1A1A1A);
  static const Color unselectedThumb = Color(0xFFE0E0E0);
}