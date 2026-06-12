import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // Keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _cartKey = 'cart_items'; // هنخزن IDs كـ String مفصولة بـ comma
  static const String _avatarKey = 'user_avatar';
  static const String _userIdKey = 'user_id';

  // ─── Token ────────────────────────────────────────────

  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ─── User Info ────────────────────────────────────────

  static Future<void> saveUserId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, id);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<void> saveAvatar(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avatarKey, url);
  }

  static Future<String?> getAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_avatarKey);
  }

  // ─── Cart ─────────────────────────────────────────────
  // بنخزن الـ cart كـ List<String> على شكل "productId:quantity"
  // مثال: ["5:2", "12:1", "8:3"]

  static Future<List<String>> _getRawCart() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_cartKey) ?? [];
  }

  static Future<Map<int, int>> getCartItems() async {
    final raw = await _getRawCart();
    final Map<int, int> result = {};
    for (String entry in raw) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        final id = int.tryParse(parts[0]);
        final qty = int.tryParse(parts[1]);
        if (id != null && qty != null) {
          result[id] = qty;
        }
      }
    }
    return result;
  }

  /// أضف منتج أو زود كميته لو موجود
  static Future<void> addToCart(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final cart = await getCartItems();

    if (cart.containsKey(productId)) {
      cart[productId] = cart[productId]! + 1;
    } else {
      cart[productId] = 1;
    }

    final raw = cart.entries.map((e) => '${e.key}:${e.value}').toList();
    await prefs.setStringList(_cartKey, raw);
  }

  /// نقص كمية — لو وصلت صفر اشيله
  static Future<void> decreaseFromCart(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final cart = await getCartItems();

    if (cart.containsKey(productId)) {
      if (cart[productId]! > 1) {
        cart[productId] = cart[productId]! - 1;
      } else {
        cart.remove(productId);
      }
    }

    final raw = cart.entries.map((e) => '${e.key}:${e.value}').toList();
    await prefs.setStringList(_cartKey, raw);
  }

  /// شيل منتج بالكامل
  static Future<void> removeFromCart(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final cart = await getCartItems();
    cart.remove(productId);
    final raw = cart.entries.map((e) => '${e.key}:${e.value}').toList();
    await prefs.setStringList(_cartKey, raw);
  }

  /// عدد الـ items في الـ cart (لأيقونة الـ badge)
  static Future<int> getCartCount() async {
    final cart = await getCartItems();
    return cart.values.fold<int>(0, (sum, qty) => sum + qty);
  }

  /// امسح الـ cart كله
  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  // ─── Logout ───────────────────────────────────────────

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}