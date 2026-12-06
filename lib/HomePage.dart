import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'crud.dart';
import 'login.dart';
import 'Product_View.dart';
import 'Cart_Page.dart';
import 'Favorite_Page.dart';
import 'ProfilePage.dart';
import 'Custom_DressmakingPage.dart';
import 'AlterationsPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const purple = Color(0xFF49266F);
  static const cream = Color(0xFFFFF9F6);

  int selectedCategory = 0;
  int selectedNavIndex = 0;
  String? profilePhotoUrl;

  @override
  void initState() {
    super.initState();
    unawaited(_loadProfilePhoto());
  }

  final categories = const [
    'For You',
    'Dresses',
    'Formal',
    'Casual',
    'Traditional',
  ];

  final designs = const [
    _Design(
      name: 'Modern Filipiniana',
      tailor: 'by Isabella Atelier',
      price: '₱2,800',
      rating: 4.9,
      icon: Icons.checkroom,
      color: Color(0xFFECCFC4),
      description: 'A refined modern Filipiniana crafted with elegant sleeves, delicate details, and a graceful silhouette. Designed for formal occasions while keeping traditional Filipino style at the heart.',
    ),
    _Design(
      name: 'Tailored Linen Suit',
      tailor: 'by Nuva Tailoring',
      price: '₱4,500',
      rating: 4.8,
      icon: Icons.dry_cleaning,
      color: Color(0xFFD9D4C6),
      description: 'A comfortable tailored linen suit with clean lines and a polished fit. Ideal for celebrations, formal meetings, and elevated everyday wear.',
    ),
    _Design(
      name: 'Evening Silk Dress',
      tailor: 'by Lila Designs',
      price: '₱3,250',
      rating: 4.7,
      icon: Icons.woman,
      color: Color(0xFFD6C3DE),
      description: 'An elegant silk dress with a flowing cut and understated finish. Perfect for evening events, special occasions, and formal dinners.',
    ),
  ];

  final services = const [
    _Service(
      name: 'Custom Dressmaking',
      description: 'Made to fit your style',
      price: 'From ₱1,200',
      icon: Icons.design_services,
    ),
    _Service(
      name: 'Alterations',
      description: 'Perfect fit adjustments',
      price: 'From ₱300',
      icon: Icons.content_cut,
    ),
  ];

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: purple),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openProfile() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
    if (mounted) await _loadProfilePhoto();
  }

  Future<void> _loadProfilePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final profile = await CrudService('users').read(user.uid);
      final storedUrl = profile?['photoUrl'];
      if (!mounted) return;
      setState(() {
        profilePhotoUrl = storedUrl is String && storedUrl.trim().isNotEmpty
            ? storedUrl.trim()
            : user.photoURL;
      });
    } on FirebaseException catch (error) {
      debugPrint(
        'Could not load profile picture: ${error.message ?? error.code}',
      );
      if (!mounted) return;
      setState(() => profilePhotoUrl = user.photoURL);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good morning',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Discover your style',
                            style: TextStyle(
                              color: Color(0xFF49375E),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: purple,
                      ),
                      icon: const Icon(Icons.notifications_none),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => unawaited(_openProfile()),
                      tooltip: 'Open profile',
                      padding: EdgeInsets.zero,
                      icon: CircleAvatar(
                        radius: 21,
                        backgroundColor: purple,
                        child: profilePhotoUrl == null
                            ? const Icon(Icons.person, color: Colors.white)
                            : ClipOval(
                                child: Image.network(
                                  profilePhotoUrl!,
                                  width: 42,
                                  height: 42,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _logout,
                      tooltip: 'Log out',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: purple,
                      ),
                      icon: const Icon(Icons.logout),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search designs or tailors',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _FeaturedBanner(
                onExplore: () => setState(() => selectedCategory = 1),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 70,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final selected = selectedCategory == index;
                    return ChoiceChip(
                      label: Text(categories[index]),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => selectedCategory = index);
                      },
                      selectedColor: purple,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF49375E),
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected
                            ? purple
                            : purple.withValues(alpha: 0.12),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: _SectionTitle(title: 'Popular designs'),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 285,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  itemCount: designs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) =>
                      _DesignCard(design: designs[index]),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: _SectionTitle(title: 'Tailoring services'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              sliver: SliverList.separated(
                itemCount: services.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _ServiceCard(service: services[index]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: selectedNavIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
            return;
          }
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritePage()),
            );
            return;
          }
          if (index == 4) {
            unawaited(_openProfile());
            return;
          }
          setState(() => selectedNavIndex = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEDE1F1),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: purple),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag, color: purple),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF49266F), Color(0xFF7655A6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: 10,
            top: 13,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            right: 17,
            top: 20,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF49266F).withValues(alpha: 0.20),
              ),
              child: const CustomPaint(painter: _HangerPainter()),
            ),
          ),
          const Positioned(
            left: 18,
            top: 17,
            child: Text(
              'Made for you',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Positioned(
            left: 18,
            top: 48,
            child: Text(
              'Find a style and tailor\nthat fits your story.',
              style: TextStyle(
                color: Color(0xFFF1EAF6),
                fontSize: 12,
                height: 1.28,
              ),
            ),
          ),
          Positioned(
            left: 18,
            top: 95,
            child: FilledButton(
              onPressed: onExplore,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF49266F),
                minimumSize: const Size(70, 30),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Explore',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HangerPainter extends CustomPainter {
  const _HangerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final center = Offset(size.width / 2, size.height / 2);
    final hook = Path()
      ..moveTo(center.dx - 1, center.dy - 30)
      ..arcToPoint(
        Offset(center.dx + 9, center.dy - 39),
        radius: const Radius.circular(9),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(center.dx + 1, center.dy - 27),
        radius: const Radius.circular(7),
        clockwise: true,
      );
    canvas.drawPath(hook, paint);

    final hanger = Path()
      ..moveTo(center.dx, center.dy - 27)
      ..lineTo(center.dx - 17, center.dy - 12)
      ..lineTo(center.dx - 29, center.dy - 2)
      ..lineTo(center.dx + 29, center.dy - 2)
      ..lineTo(center.dx + 17, center.dy - 12)
      ..close();
    canvas.drawPath(hanger, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF49375E),
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(onPressed: () {}, child: const Text('See all')),
        ],
      ),
    );
  }
}

class _DesignCard extends StatefulWidget {
  const _DesignCard({required this.design});

  final _Design design;

  @override
  State<_DesignCard> createState() => _DesignCardState();
}

class _DesignCardState extends State<_DesignCard> {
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
    final design = widget.design;
    final favoriteItem = FavoriteItem(
      name: design.name,
      tailor: design.tailor,
      price: design.price,
      rating: design.rating,
      icon: design.icon,
      color: design.color,
      description: design.description,
    );
    final saved = favoriteStore.contains(design.name);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductView(
              name: design.name,
              tailor: design.tailor,
              price: design.price,
              rating: design.rating,
              icon: design.icon,
              color: design.color,
              description: design.description,
            ),
          ),
        );
      },
      child: Container(
        width: 210,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: design.color,
                    child: Icon(
                      design.icon,
                      size: 82,
                      color: const Color(0xFF49266F),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      onPressed: () => favoriteStore.toggle(favoriteItem),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF49266F),
                      ),
                      icon: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    design.tailor,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        design.price,
                        style: const TextStyle(
                          color: Color(0xFF49266F),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        design.rating.toString(),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final _Service service;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: service.name == 'Custom Dressmaking'
          ? () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomDressmakingPage()),
            )
          : service.name == 'Alterations'
          ? () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlterationsPage()),
            )
          : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF49266F).withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE1F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(service.icon, color: const Color(0xFF49266F)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    service.description,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    service.price,
                    style: const TextStyle(
                      color: Color(0xFF49266F),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _Design {
  final String name;
  final String tailor;
  final String price;
  final double rating;
  final IconData icon;
  final Color color;
  final String description;

  const _Design({
    required this.name,
    required this.tailor,
    required this.price,
    required this.rating,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class _Service {
  final String name;
  final String description;
  final String price;
  final IconData icon;

  const _Service({
    required this.name,
    required this.description,
    required this.price,
    required this.icon,
  });
}
