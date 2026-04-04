import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/home_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import 'restaurant_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().loadInitial();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.read<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, ${user?.name.split(' ').first ?? 'there'}!',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
            const Text('What would you like to eat?', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF1A1A2E)),
                  onPressed: () => context.push('/cart'),
                ),
                if (cart.itemCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
                      child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF1A1A2E)),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: (q) => context.read<HomeProvider>().search(q),
              decoration: InputDecoration(
                hintText: 'Search restaurants...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          // Categories
          Consumer<HomeProvider>(
            builder: (_, home, __) {
              if (home.categories.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: home.categories.length,
                  itemBuilder: (_, i) {
                    final cat = home.categories[i];
                    final selected = home.selectedCategoryId == cat.id;
                    return GestureDetector(
                      onTap: () => home.selectCategory(cat.id),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: selected ? theme.colorScheme.primary : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? theme.colorScheme.primary : Colors.grey[300]!),
                        ),
                        child: Center(
                          child: Text(cat.name,
                              style: TextStyle(color: selected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.w500, fontSize: 13)),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          // Restaurant list
          Expanded(
            child: Consumer<HomeProvider>(
              builder: (_, home, __) {
                if (home.status == HomeStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (home.status == HomeStatus.error) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text(home.error ?? 'Failed to load', style: const TextStyle(color: Colors.grey)),
                    TextButton(onPressed: () => home.loadInitial(), child: const Text('Retry')),
                  ]));
                }
                if (home.restaurants.isEmpty) {
                  return const Center(child: Text('No restaurants found', style: TextStyle(color: Colors.grey)));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: home.restaurants.length,
                  itemBuilder: (_, i) {
                    final r = home.restaurants[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => RestaurantDetailScreen(restaurant: r),
                        )),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: r.imageUrl.isNotEmpty
                                  ? Image.network(r.imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _imagePlaceholder())
                                  : _imagePlaceholder(),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text(r.category.name, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                    ]),
                                  ),
                                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                    Row(children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 16),
                                      const SizedBox(width: 4),
                                      Text(r.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ]),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: r.isOpen ? Colors.green[50] : Colors.red[50],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(r.isOpen ? 'Open' : 'Closed',
                                          style: TextStyle(color: r.isOpen ? Colors.green : Colors.red, fontSize: 12)),
                                    ),
                                  ]),
                                ],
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
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 1) context.push('/orders');
          if (i == 2) context.push('/cart');
        },
        selectedItemColor: theme.colorScheme.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), activeIcon: Icon(Icons.shopping_cart), label: 'Cart'),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
        height: 150,
        color: Colors.grey[200],
        child: const Center(child: Icon(Icons.restaurant, size: 48, color: Colors.grey)),
      );
}
