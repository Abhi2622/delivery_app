import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/entities/restaurant.dart';
import '../../data/datasources/restaurant_remote_datasource.dart';
import '../../data/models/restaurant_model.dart';
import '../../../../core/utils/injection.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final Restaurant restaurant;
  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  List<MenuItemModel> _menuItems = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final items = await sl<RestaurantRemoteDatasource>().getMenu(widget.restaurant.id);
      setState(() { _menuItems = items; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = widget.restaurant;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              background: r.imageUrl.isNotEmpty
                  ? Image.network(r.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]))
                  : Container(color: Colors.grey[300]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(r.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(width: 12),
                Text(r.category.name, style: TextStyle(color: Colors.grey[600])),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: r.isOpen ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(r.isOpen ? 'Open' : 'Closed',
                      style: TextStyle(color: r.isOpen ? Colors.green : Colors.red, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            SliverFillRemaining(
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.grey)),
                TextButton(onPressed: _loadMenu, child: const Text('Retry')),
              ])),
            )
          else if (_menuItems.isEmpty)
            const SliverFillRemaining(child: Center(child: Text('No menu items', style: TextStyle(color: Colors.grey))))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _MenuItemCard(item: _menuItems[i], restaurantId: r.id),
                  childCount: _menuItems.length,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.itemCount == 0) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () => context.push('/cart'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('View Cart (${cart.itemCount} items)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final int restaurantId;
  const _MenuItemCard({required this.item, required this.restaurantId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            if (item.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(item.imageUrl, width: 72, height: 72, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 72, height: 72, color: Colors.grey[200],
                        child: const Icon(Icons.fastfood, color: Colors.grey))),
              )
            else
              Container(width: 72, height: 72, decoration: BoxDecoration(color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.fastfood, color: Colors.grey)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
                const SizedBox(height: 6),
                Text('₹${item.price.toStringAsFixed(0)}',
                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 15)),
              ]),
            ),
            Consumer<CartProvider>(
              builder: (_, cart, __) {
                final qty = cart.getQuantity(item.id);
                if (qty == 0) {
                  return ElevatedButton(
                    onPressed: () => cart.addItem(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(64, 36),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Add'),
                  );
                }
                return Row(mainAxisSize: MainAxisSize.min, children: [
                  _QtyButton(icon: Icons.remove, onTap: () => cart.removeItem(item.id)),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  _QtyButton(icon: Icons.add, onTap: () => cart.addItem(item)),
                ]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}
