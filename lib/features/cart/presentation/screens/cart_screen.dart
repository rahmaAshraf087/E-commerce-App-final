import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce/core/api/local_storage.dart';
import 'package:ecommerce/features/products/data/models/product_model.dart';
import 'package:ecommerce/features/products/data/products_api/products_api.dart';
import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onCartUpdated;
  const CartScreen({super.key, this.onCartUpdated});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // المنتجات في الـ cart: product + quantity
  List<MapEntry<ProductModel, int>> _cartEntries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _isLoading = true);
    try {
      // 1. جيب الـ IDs + quantities من SharedPreferences
      final Map<int, int> cartMap = await LocalStorage.getCartItems();

      if (cartMap.isEmpty) {
        if (!mounted) return;
        setState(() {
          _cartEntries = [];
          _isLoading = false;
        });
        return;
      }

      // 2. جيب كل منتج من الـ API بالـ ID بتاعه
      final List<MapEntry<ProductModel, int>> entries = [];
      for (final entry in cartMap.entries) {
        try {
          final product = await ProductsApi().getProductById(entry.key);
          entries.add(MapEntry(product, entry.value));
        } catch (_) {
          // لو المنتج اتمسح من السيرفر — نتجاهله
        }
      }

      if (!mounted) return;
      setState(() {
        _cartEntries = entries;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  double get _totalPrice {
    return _cartEntries.fold(0.0, (sum, entry) {
      return sum + ((entry.key.price ?? 0) * entry.value);
    });
  }

  Future<void> _increase(int productId) async {
    await LocalStorage.addToCart(productId);
    widget.onCartUpdated?.call();
    await _loadCart();
  }

  Future<void> _decrease(int productId) async {
    await LocalStorage.decreaseFromCart(productId);
    widget.onCartUpdated?.call();
    await _loadCart();
  }

  Future<void> _remove(int productId) async {
    await LocalStorage.removeFromCart(productId);
    widget.onCartUpdated?.call();
    await _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (_cartEntries.isNotEmpty)
            TextButton(
              onPressed: () async {
                await LocalStorage.clearCart();
                widget.onCartUpdated?.call();
                await _loadCart();
              },
              child: const Text('Clear All', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cartEntries.isEmpty
          ? _buildEmptyCart()
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _cartEntries.length,
              itemBuilder: (context, index) {
                final product = _cartEntries[index].key;
                final quantity = _cartEntries[index].value;
                return _buildCartItem(product, quantity);
              },
            ),
          ),
          _buildCheckoutSection(),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add products to get started',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(ProductModel product, int quantity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black,
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          // صورة المنتج
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: product.firstImage.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: product.firstImage,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 80,
                height: 80,
                color: Colors.blue.shade50,
                child: const Icon(Icons.shopping_bag_outlined, color: Colors.blue),
              ),
              errorWidget: (context, url, error) => Container(
                width: 80,
                height: 80,
                color: Colors.blue.shade50,
                child: const Icon(Icons.shopping_bag_outlined, color: Colors.blue),
              ),
            )
                : Container(
              width: 80,
              height: 80,
              color: Colors.blue.shade50,
              child: const Icon(Icons.shopping_bag_outlined, color: Colors.blue),
            ),
          ),
          const SizedBox(width: 16),
          // اسم المنتج والسعر
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${((product.price ?? 0) * quantity).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // أزرار الكمية + حذف
          Column(
            children: [
              Row(
                children: [
                  _buildQtyBtn(Icons.remove, () => _decrease(product.id!)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _buildQtyBtn(Icons.add, () => _increase(product.id!)),
                ],
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _remove(product.id!),
                child: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.black),
      ),
    );
  }

  Widget _buildCheckoutSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black,
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
              Text(
                '\$${_totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Checkout coming soon!'),
                    backgroundColor: Colors.blue,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}