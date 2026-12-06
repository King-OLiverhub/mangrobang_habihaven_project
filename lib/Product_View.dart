import 'package:flutter/material.dart';

import 'Cart_Page.dart';
import 'Favorite_Page.dart';

class ProductView extends StatefulWidget {
  const ProductView({
    super.key,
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

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  static const purple = Color(0xFF49266F);
  static const cream = Color(0xFFFFF9F6);

  String selectedSize = 'M';
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    favoriteStore.addListener(_refreshFavorite);
  }

  @override
  void dispose() {
    favoriteStore.removeListener(_refreshFavorite);
    super.dispose();
  }

  void _refreshFavorite() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final favoriteItem = FavoriteItem(
      name: widget.name,
      tailor: widget.tailor,
      price: widget.price,
      rating: widget.rating,
      icon: widget.icon,
      color: widget.color,
      description: widget.description,
    );
    final saved = favoriteStore.contains(widget.name);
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
          'Product Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => favoriteStore.toggle(favoriteItem),
            icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            color: purple,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Icon(widget.icon, size: 120, color: purple),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: purple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.tailor,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            widget.price,
                            style: const TextStyle(
                              color: purple,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            widget.rating.toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            ' (128 reviews)',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.description,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Select Size',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: ['XS', 'S', 'M', 'L', 'XL'].map((size) {
                          final selected = selectedSize == size;
                          return ChoiceChip(
                            label: Text(size),
                            selected: selected,
                            selectedColor: purple,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : purple,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) {
                              setState(() => selectedSize = size);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Customer Feedback',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _FeedbackTile(
                        name: 'Maria S.',
                        comment: 'Beautiful quality and the fit is elegant. Highly recommended!',
                        rating: widget.rating,
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'You may also like',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 150,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: const [
                            _RecommendationCard(
                              name: 'Linen Suit',
                              price: '₱4,500',
                              icon: Icons.dry_cleaning,
                              color: Color(0xFFD9D4C6),
                            ),
                            SizedBox(width: 12),
                            _RecommendationCard(
                              name: 'Silk Dress',
                              price: '₱3,250',
                              icon: Icons.woman,
                              color: Color(0xFFD6C3DE),
                            ),
                            SizedBox(width: 12),
                            _RecommendationCard(
                              name: 'Formal Gown',
                              price: '₱5,100',
                              icon: Icons.checkroom,
                              color: Color(0xFFE8CFCF),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEDE7EF))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EDF5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => setState(() => quantity++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final unitPrice = parseCartPrice(widget.price);
                        cartStore.addItem(
                          CartItem(
                            name: widget.name,
                            tailor: widget.tailor,
                            price: unitPrice,
                            quantity: quantity,
                            size: selectedSize,
                            icon: widget.icon,
                            color: widget.color,
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '$quantity x ${widget.name} added to cart',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text(
                        'Add to Cart',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackTile extends StatelessWidget {
  const _FeedbackTile({
    required this.name,
    required this.comment,
    required this.rating,
  });

  final String name;
  final String comment;
  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFECCFC4),
                child: Icon(Icons.person, color: Color(0xFF49266F)),
              ),
              const SizedBox(width: 10),
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              const Icon(Icons.star, size: 16, color: Colors.amber),
              const SizedBox(width: 3),
              Text(rating.toString()),
            ],
          ),
          const SizedBox(height: 10),
          Text(comment, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.name,
    required this.price,
    required this.icon,
    required this.color,
  });

  final String name;
  final String price;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 145,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: color,
              child: Icon(icon, size: 58, color: const Color(0xFF49266F)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  price,
                  style: const TextStyle(
                    color: Color(0xFF49266F),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
