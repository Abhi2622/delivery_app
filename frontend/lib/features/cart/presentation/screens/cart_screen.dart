import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/injection.dart';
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

  // Held while Razorpay is open (needed in callbacks)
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

  // ── Razorpay callbacks ──────────────────────────────────────────────────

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(orderProvider.error ?? 'Failed to place order'), backgroundColor: Colors.red),
      );
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _paymentInProgress = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment failed: ${response.message}'), backgroundColor: Colors.red),
    );
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    // Not handling external wallets
  }

  // ── Checkout flow ───────────────────────────────────────────────────────

  Future<void> _checkout(BuildContext context, CartProvider cart) async {
    final addressId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const _AddressSheet(),
    );
    if (addressId == null || !context.mounted) return;

    setState(() => _paymentInProgress = true);

    try {
      final dio = sl<DioClient>().dio;
      // Amount in paise (1 INR = 100 paise)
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
        'name': 'Delivery App',
        'description': 'Food Order',
        'prefill': {
          'contact': '',
          'email': '',
        },
        'theme': {'color': '#FF6B35'},
      });
    } catch (e) {
      setState(() => _paymentInProgress = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not initiate payment: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (_, cart, __) {
          if (cart.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text('Your cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey)),
              ]),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final ci = cart.items[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(ci.item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                              const SizedBox(height: 4),
                              Text('₹${ci.item.price.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey[600])),
                            ]),
                          ),
                          Row(children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.removeItem(ci.item.id),
                              color: theme.colorScheme.primary,
                            ),
                            Text('${ci.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.addItem(ci.item),
                              color: theme.colorScheme.primary,
                            ),
                          ]),
                          Text('₹${ci.subtotal.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              // Total + Checkout
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
                ),
                child: Column(children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('₹${cart.total.toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _paymentInProgress ? null : () => _checkout(context, cart),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _paymentInProgress
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : const Text('Proceed to Pay', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Address bottom sheet ──────────────────────────────────────────────────

class _AddressSheet extends StatefulWidget {
  const _AddressSheet();

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _addressController = TextEditingController();
  final _labelController = TextEditingController(text: 'Home');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _addressController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_addressController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a delivery address');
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
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Delivery Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(
          controller: _labelController,
          decoration: InputDecoration(
            labelText: 'Label (e.g. Home, Work)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _addressController,
          maxLines: 2,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Full Address',
            hintText: 'Street, City, Pincode',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            errorText: _error,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _confirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Confirm Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    );
  }
}
