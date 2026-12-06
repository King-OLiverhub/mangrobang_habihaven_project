import 'package:flutter/material.dart';

import 'Product_View.dart';

class FavoriteItem {
  const FavoriteItem({
    required this.name,
    required this.tailor,
    required this.price,
    required this.rating,
    required this.icon,
    required this.color,
    required this.description,
  });

  final String name;
  final String tailor;
  final String price;
  final double rating;
  final IconData icon;
  final Color color;
  final String description;

  String get key => name;
}

class FavoriteStore extends ChangeNotifier {
  final List<FavoriteItem> _items = [];

  List<FavoriteItem> get items => List.unmodifiable(_items);

  bool contains(String name) => _items.any((item) => item.key == name);

  void toggle(FavoriteItem item) {
    final existingIndex = _items.indexWhere(
      (favorite) => favorite.key == item.key,
    );
    if (existingIndex >= 0) {
      _items.removeAt(existingIndex);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void remove(String name) {
    _items.removeWhere((item) => item.key == name);
    notifyListeners();
  }
}

final FavoriteStore favoriteStore = FavoriteStore();

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  static const purple = Color(0xFF49266F);
  static const cream = Color(0xFFFFF9F6);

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
          'My Favorites',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: favoriteStore,
        builder: (context, _) {
          if (favoriteStore.items.isEmpty) {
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
                        Icons.favorite_border,
                        size: 58,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No favorites yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: purple,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap the heart on a product to save it here.',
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

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: favoriteStore.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = favoriteStore.items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductView(
                        name: item.name,
                        tailor: item.tailor,
                        price: item.price,
                        rating: item.rating,
                        icon: item.icon,
                        color: item.color,
                        description: item.description,
                      ),
                    ),
                  );
                },
                child: Container(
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
                        child: Icon(item.icon, size: 58, color: purple),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 8, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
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
                                        favoriteStore.remove(item.key),
                                    icon: const Icon(
                                      Icons.favorite,
                                      color: purple,
                                      size: 20,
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
                              const Spacer(),
                              Row(
                                children: [
                                  Text(
                                    item.price,
                                    style: const TextStyle(
                                      color: purple,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.star,
                                    size: 16,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    item.rating.toString(),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
