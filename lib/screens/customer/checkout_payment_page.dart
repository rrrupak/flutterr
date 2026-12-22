import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';

class CheckoutPaymentPage extends StatefulWidget {
  const CheckoutPaymentPage({super.key});

  @override
  State<CheckoutPaymentPage> createState() => _CheckoutPaymentPageState();
}

class _CheckoutPaymentPageState extends State<CheckoutPaymentPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  final _upiCtrl = TextEditingController(text: 'aarav@okhdfcbank');
  final _cardNumCtrl = TextEditingController();
  final _cardExpCtrl = TextEditingController();
  final _cardCvvCtrl = TextEditingController();

  PaymentMethod selectedMethod = PaymentMethod.upi;
  String selectedBank = 'HDFC Bank';
  int selectedEmiMonths = 6;
  bool processing = false;
  bool initialized = false;

  static const _banks = [
    'HDFC Bank',
    'ICICI Bank',
    'State Bank of India',
    'Axis Bank',
    'Kotak Mahindra Bank',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      final user = StoreScope.of(context).currentUser;
      _nameCtrl.text = user?.name ?? '';
      _phoneCtrl.text = user?.phone ?? '';
      _addressCtrl.text = '214 MG Road, Indiranagar';
      _cityCtrl.text = 'Bengaluru';
      _pinCtrl.text = '560038';
      initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    _upiCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardExpCtrl.dispose();
    _cardCvvCtrl.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_nameCtrl.text.trim().isEmpty) return 'Enter recipient name.';
    if (_phoneCtrl.text.trim().length < 10) return 'Enter a valid mobile number.';
    if (_addressCtrl.text.trim().isEmpty || _cityCtrl.text.trim().isEmpty) {
      return 'Enter delivery address and city.';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(_pinCtrl.text.trim())) {
      return 'Enter a valid 6-digit PIN code.';
    }
    if (selectedMethod == PaymentMethod.upi &&
        !_upiCtrl.text.trim().contains('@')) {
      return 'Enter a valid UPI ID (e.g. name@okaxis).';
    }
    if (selectedMethod == PaymentMethod.card &&
        _cardNumCtrl.text.replaceAll(' ', '').length < 12) {
      return 'Enter a valid card number (demo: any 12–16 digits).';
    }
    return null;
  }

  Future<void> _payNow() async {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    setState(() => processing = true);
    // Simulate payment gateway authorization handshake.
    // Replace with Razorpay / Stripe SDK checkout + server signature verify for production.
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    final store = StoreScope.of(context);
    try {
      final order = await store.placeOrder(
        customerName: _nameCtrl.text,
        customerPhone: _phoneCtrl.text,
        address:
            '${_addressCtrl.text.trim()}, ${_cityCtrl.text.trim()} - ${_pinCtrl.text.trim()}',
        paymentMethod: selectedMethod,
        emiMonths: selectedMethod == PaymentMethod.emi ? selectedEmiMonths : null,
      );

      if (!mounted) return;
      setState(() => processing = false);
      await _showSuccessDialog(order);
    } catch (e) {
      if (!mounted) return;
      setState(() => processing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order failed: $e')),
      );
    }
  }

  Future<void> _showSuccessDialog(OrderRecord order) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 82,
                color: BrandColors.mint,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Order Confirmed!',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Order ${order.id}',
              style: const TextStyle(
                color: BrandColors.sky,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paid via ${order.paymentMethod.title} (${order.paymentStatus})\n'
              'Amount: ${money(order.total)}\n'
              'TXN: ${order.transactionId}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 14),
            Text(
              'The store admin has received your order live and stock has been reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Track Order'),
              ),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    StoreScope.of(context).setCustomerTab(3);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final total = store.total;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Payment')),
      body: BentoBackdrop(
        child: store.cart.isEmpty && !processing
          ? const Center(child: Text('Your cart is empty.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
              children: [
                // Gateway mode note
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BrandColors.blue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: BrandColors.sky.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: BrandColors.sky, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Secure Payment Gateway (Sandbox Demo Mode) — ready to plug in live Razorpay / Stripe keys & backend verification.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Step 1: Delivery Details
                const Text(
                  '1. Delivery Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                BrandCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Full name'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Mobile number'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _addressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Street / Area / Landmark',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _cityCtrl,
                              decoration: const InputDecoration(labelText: 'City'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _pinCtrl,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              decoration: const InputDecoration(
                                labelText: 'PIN code',
                                counterText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Step 2: Payment Method Selector
                const Text(
                  '2. Choose Payment Method',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...PaymentMethod.values.map((m) {
                  final sel = m == selectedMethod;
                  return BrandCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    onTap: () => setState(() => selectedMethod = m),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              sel
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: sel ? BrandColors.sky : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              m.icon,
                              color: sel ? BrandColors.sky : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    m.subtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (sel && m == PaymentMethod.upi) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _upiCtrl,
                            decoration: const InputDecoration(
                              labelText: 'UPI ID',
                              hintText: 'yourname@okaxis',
                            ),
                          ),
                        ],
                        if (sel && m == PaymentMethod.card) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _cardNumCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Card Number',
                              hintText: '4242 4242 4242 4242',
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _cardExpCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Expiry (MM/YY)',
                                    hintText: '12/28',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _cardCvvCtrl,
                                  obscureText: true,
                                  maxLength: 4,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'CVV',
                                    counterText: '',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (sel && m == PaymentMethod.netBanking) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: selectedBank,
                            decoration: const InputDecoration(
                              labelText: 'Select Bank',
                            ),
                            items: _banks
                                .map(
                                  (b) => DropdownMenuItem(
                                    value: b,
                                    child: Text(b),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => selectedBank = v);
                            },
                          ),
                        ],
                        if (sel && m == PaymentMethod.emi) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [3, 6, 9].map((months) {
                              return ChoiceChip(
                                label: Text(
                                  '$months mo · ${money(total / months)}/mo',
                                ),
                                selected: selectedEmiMonths == months,
                                onSelected: (_) =>
                                    setState(() => selectedEmiMonths = months),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),

                // Price Breakdown
                BrandCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Row('Items (${store.cartCount})', money(store.subtotal)),
                      if (store.discount > 0)
                        _Row(
                          'Coupon (${store.coupon})',
                          '− ${money(store.discount)}',
                          color: BrandColors.mint,
                        ),
                      _Row(
                        'Delivery',
                        store.delivery == 0 ? 'FREE' : money(store.delivery),
                      ),
                      const Divider(height: 18),
                      _Row('Payable Now', money(total), bold: true),
                    ],
                  ),
                ),
              ],
            ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: processing ? null : _payNow,
              icon: processing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.lock),
              label: Text(
                processing
                    ? 'Processing payment…'
                    : (selectedMethod == PaymentMethod.cod
                        ? 'Place Order (COD) • ${money(total)}'
                        : 'Pay Securely • ${money(total)}'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _Row(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final s = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 16 : 13.5,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: s), Text(value, style: s)],
      ),
    );
  }
}
