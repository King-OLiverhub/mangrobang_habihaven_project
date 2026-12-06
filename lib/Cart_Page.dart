import 'package:flutter/material.dart';

import 'Payment_Page.dart';

class CartItem {
  const CartItem({
    required this.name,
    required this.tailor,
    required this.price,
    required this.quantity,
    required this.size,
    required this.icon,
    required this.color,
    this.imageUrl,
  });

  final String name;
  final String tailor;
  final double price;
  final int quantity;
  final String size;
  final IconData icon;
  final Color color;
  final String? imageUrl;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      name: name,
      tailor: tailor,
      price: price,
      quantity: quantity ?? this.quantity,
      size: size,
      icon: icon,
      color: color,
      imageUrl: imageUrl,
    );
  }

  String get key => '$name|$size';
}

class CartStore extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get subtotal =>
      _items.fold(0, (total, item) => total + (item.price * item.quantity));

  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  void addItem(CartItem item) {
    final existingIndex = _items.indexWhere(
      (existing) => existing.key == item.key,
    );

    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void setQuantity(String key, int quantity) {
    final index = _items.indexWhere((item) => item.key == key);
    if (index < 0) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void removeItem(String key) {
    _items.removeWhere((item) => item.key == key);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

final CartStore cartStore = CartStore();

double parseCartPrice(String price) {
  final match = RegExp(r'[0-9]+(?:\.[0-9]+)?').firstMatch(price);
  return match == null ? 0 : double.tryParse(match.group(0)!) ?? 0;
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  static const purple = Color(0xFF49266F);
  static const cream = Color(0xFFFFF9F6);

  String _formatPeso(double amount) =>
      '₱${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        surfaceTintColor: cream,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: cartStore,
        builder: (context, _) {
          if (cartStore.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1E8F3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 58,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Your cart is empty',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Explore designs and add something you love.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        minimumSize: const Size(210, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text(
                        'Discover Designs',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  itemCount: cartStore.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = cartStore.items[index];
                    return Container(
                      height: 138,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 118,
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: item.color,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: item.imageUrl == null
                                ? Icon(item.icon, size: 58, color: purple)
                                : Image.network(
                                    item.imageUrl!,
                                    width: 118,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      item.icon,
                                      size: 58,
                                      color: purple,
                                    ),
                                  ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(4, 12, 8, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            cartStore.removeItem(item.key),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: Colors.grey,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    item.tailor,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Size: ${item.size}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Text(
                                        _formatPeso(item.price),
                                        style: const TextStyle(
                                          color: purple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3EDF5),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              onPressed: () =>
                                                  cartStore.setQuantity(
                                                    item.key,
                                                    item.quantity - 1,
                                                  ),
                                              icon: const Icon(Icons.remove),
                                              iconSize: 16,
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            Text(
                                              '${item.quantity}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  cartStore.setQuantity(
                                                    item.key,
                                                    item.quantity + 1,
                                                  ),
                                              icon: const Icon(Icons.add),
                                              iconSize: 16,
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFEDE7EF))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Subtotal',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _formatPeso(cartStore.subtotal),
                            style: const TextStyle(
                              color: purple,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentPage(
                                amount: cartStore.subtotal,
                                itemCount: cartStore.itemCount,
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: purple,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Checkout (${cartStore.itemCount})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
