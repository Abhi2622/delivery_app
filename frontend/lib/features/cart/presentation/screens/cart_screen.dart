import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/location_service.dart';
import '../providers/cart_provider.dart';
import '../../../orders/presentation/providers/order_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Razorpay _razorpay;
  bool _paymentInProgress = false;

  int? _pendingAddressId;
  List<Map<String, dynamic>> _pendingItems = [];
  int? _pendingRestaurantId;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;
    final orderProvider = context.read<OrderProvider>();
    final cart = context.read<CartProvider>();

    setState(() => _paymentInProgress = true);

    final success = await orderProvider.placeOrderViaPayment(
      razorpayOrderId: response.orderId!,
      razorpayPaymentId: response.paymentId!,
      razorpaySignature: response.signature!,
      restaurantId: _pendingRestaurantId!,
      addressId: _pendingAddressId!,
      items: _pendingItems,
    );

    setState(() => _paymentInProgress = false);

    if (!mounted) return;
    if (success) {
      cart.clear();
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(orderProvider.error ?? 'Failed to place order'), backgroundColor: AppColors.error),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 64),
            ),
            const SizedBox(height: 24),
            const Text('Order Placed!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.secondary)),
            const SizedBox(height: 12),
            const Text('Your delicious food is being prepared.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(200, 52)),
              child: const Text('Back to Home'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _paymentInProgress = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment failed: ${response.message}'), backgroundColor: AppColors.error),
    );
  }

  void _onExternalWallet(ExternalWalletResponse response) {}

  Future<void> _checkout(BuildContext context, CartProvider cart) async {
    final addressId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddressSheet(),
    );
    if (addressId == null || !context.mounted) return;

    setState(() => _paymentInProgress = true);

    try {
      final dio = sl<DioClient>().dio;
      final amountInPaise = (cart.total * 100).round();
      final response = await dio.post('/payments/create-order', data: {'amount': amountInPaise});

      final razorpayOrderId = response.data['razorpay_order_id'] as String;
      final key = response.data['key'] as String;

      _pendingAddressId = addressId;
      _pendingRestaurantId = cart.restaurantId;
      _pendingItems = cart.items.map((ci) => {
        'menu_item_id': ci.item.id,
        'name': ci.item.name,
        'quantity': ci.quantity,
        'price': ci.item.price,
      }).toList();

      setState(() => _paymentInProgress = false);

      _razorpay.open({
        'key': key,
        'amount': amountInPaise,
        'currency': 'INR',
        'order_id': razorpayOrderId,
        'name': 'FoodGo',
        'description': 'Payment for your order',
        'prefill': {'contact': '', 'email': ''},
        'theme': {'color': '#FF6B35'},
      });
    } catch (e) {
      if (mounted) setState(() => _paymentInProgress = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error initiating payment: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Cart', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.secondary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(Icons.shopping_cart_outlined, size: 72, color: AppColors.textTertiary.withOpacity(0.4)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Your cart is empty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                  const SizedBox(height: 8),
                  const Text('Hungry? Let\'s find some food!', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(200, 52)),
                    child: const Text('Start Exploring'),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final ci = cart.items[i];
                    return _CartItemRow(ci: ci, cart: cart);
                  },
                ),
              ),
              _buildCheckoutFooter(cart),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCheckoutFooter(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.secondary)),
              Text('₹${cart.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _paymentInProgress ? null : () => _checkout(context, cart),
            style: ElevatedButton.styleFrom(
              shadowColor: AppColors.primary.withOpacity(0.4),
              elevation: 8,
            ),
            child: _paymentInProgress
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : const Text('Proceed to Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final dynamic ci;
  final CartProvider cart;
  const _CartItemRow({required this.ci, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.fastfood_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ci.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text('₹${ci.item.price.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textTertiary, fontSize: 14)),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                _IconButton(icon: Icons.remove, onTap: () => cart.removeItem(ci.item.id)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('${ci.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                _IconButton(icon: Icons.add, onTap: () => cart.addItem(ci.item)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        color: Colors.transparent,
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet();

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _addressController = TextEditingController();
  final _labelController = TextEditingController(text: 'Home');
  bool _loading = false;
  bool _detectingLoading = false;
  String? _error;

  @override
  void dispose() {
    _addressController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_addressController.text.trim().isEmpty) {
      setState(() => _error = 'Delivery address is required');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final dio = sl<DioClient>().dio;
      final response = await dio.post('/users/me/addresses', data: {
        'label': _labelController.text.trim().isEmpty ? 'Home' : _labelController.text.trim(),
        'full_address': _addressController.text.trim(),
        'lat': 0.0,
        'lng': 0.0,
      });
      final addressId = response.data['id'] as int;
      if (mounted) Navigator.pop(context, addressId);
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _detectLocation() async {
    setState(() {
      _detectingLoading = true;
      _error = null;
    });

    try {
      final position = await LocationService.getCurrentPosition();
      final address = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );

      if (mounted) {
        setState(() {
          _addressController.text = address;
          _detectingLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Location Error: $e';
          _detectingLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Where to deliver?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.secondary)),
          const SizedBox(height: 24),
          TextField(
            controller: _labelController,
            decoration: const InputDecoration(labelText: 'Address Label', hintText: 'Home, Work, etc.'),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Full Address', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              TextButton.icon(
                onPressed: _detectingLoading ? null : _detectLocation,
                icon: _detectingLoading 
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                  : const Icon(Icons.my_location_rounded, size: 16),
                label: Text(_detectingLoading ? 'Detecting...' : 'Detect My Location', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _addressController,
            maxLines: 3,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Door No, Street name, City - Pincode',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _loading ? null : _confirm,
            child: _loading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : const Text('Confirm & Pay', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
