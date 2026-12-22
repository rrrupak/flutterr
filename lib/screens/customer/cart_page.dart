import 'package:flutter/material.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';
import 'checkout_payment_page.dart';

class CartPage extends StatefulWidget {
  final VoidCallback? onExploreTap;
  const CartPage({super.key, this.onExploreTap});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final entries = store.cart.entries.toList();

    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 74, color: cs.outline),
              const SizedBox(height: 12),
              const Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Browse quality-checked phones, laptops and accessories.',
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
              if (widget.onExploreTap != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: widget.onExploreTap,
                  child: const Text('Start shopping'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final remaining = AppStore.freeDeliveryAt - store.subtotal;
    final progress = (store.subtotal / AppStore.freeDeliveryAt).clamp(0.0, 1.0);

    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              'My Cart',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                remaining > 0
                    ? 'Add ${money(remaining)} more for FREE insured delivery'
                    : 'FREE insured delivery unlocked',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: remaining <= 0 ? BrandColors.mint : cs.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: remaining <= 0 ? BrandColors.mint : BrandColors.blue,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final e = entries[i];
              final p = store.byIdOrNull(e.key);
              if (p == null) return const SizedBox.shrink();
              return Dismissible(
                key: ValueKey(p.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 22),
                  decoration: BoxDecoration(
                    color: BrandColors.danger,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) {
                  final prevQty = e.value;
                  store.removeFromCart(p.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${p.name} removed'),
                        action: SnackBarAction(
                          label: 'UNDO',
                          onPressed: () => store.addToCart(p.id, prevQty),
                        ),
                      ),
                    );
                },
                child: BrandCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 72,
                          height: 72,
                          child: ProductImage(product: p, iconSize: 34),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Sold by ${p.sellerName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: BrandColors.sky,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            ConditionBadge(
                              condition: p.condition,
                              grade: p.grade,
                              compact: true,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              money(p.price * e.value),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      QtyStepper(
                        qty: e.value,
                        maxQty: p.stock,
                        onChanged: (v) => store.setQty(p.id, v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Order summary + Coupon + Proceed to Payment Gateway
        Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 102),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Column(
            children: [
              if (store.coupon != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: BrandColors.mint.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: BrandColors.mint.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_offer,
                          size: 16,
                          color: BrandColors.mint,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${store.coupon} applied — 10% off',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: BrandColors.mint,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: store.removeCoupon,
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          hintText: 'Coupon code (try CHAPTER10)',
                          isDense: true,
                          prefixIcon: Icon(Icons.local_offer_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        final ok = store.applyCoupon(_couponCtrl.text);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Coupon applied: 10% off!'
                                    : 'Invalid code. Try CHAPTER10 or SAVE10.',
                              ),
                            ),
                          );
                        if (ok) _couponCtrl.clear();
                      },
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              _SummaryRow('Subtotal', money(store.subtotal)),
              if (store.discount > 0)
                _SummaryRow(
                  'Discount (${store.coupon})',
                  '− ${money(store.discount)}',
                  color: BrandColors.mint,
                ),
              _SummaryRow(
                'Delivery',
                store.delivery == 0 ? 'FREE' : money(store.delivery),
              ),
              const Divider(height: 18),
              _SummaryRow('Total Payable', money(store.total), bold: true),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CheckoutPaymentPage(),
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: Text('Proceed to Pay • ${money(store.total)}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _SummaryRow(
    this.label,
    this.value, {
    this.bold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 17 : 13.5,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
