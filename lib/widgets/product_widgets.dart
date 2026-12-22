import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_store.dart';
import '../theme/brand_theme.dart';
import '../screens/customer/product_detail_page.dart';

/// Renders a single product media string (`data:image/...;base64,...` or `https://...`).
class ProductMediaView extends StatelessWidget {
  final String source;
  final BoxFit fit;
  final Widget fallback;

  const ProductMediaView({
    super.key,
    required this.source,
    required this.fallback,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:image/')) {
      final commaIdx = source.indexOf(',');
      if (commaIdx != -1) {
        try {
          final bytes = base64Decode(source.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => fallback,
          );
        } catch (_) {
          return fallback;
        }
      }
      return fallback;
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: source,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (_, __) => Stack(
          fit: StackFit.expand,
          children: [
            fallback,
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ],
        ),
        errorWidget: (_, __, ___) => fallback,
      );
    }

    return fallback;
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  final double iconSize;
  final int imageIndex;
  const ProductImage({
    super.key,
    required this.product,
    this.iconSize = 56,
    this.imageIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            product.color.withValues(alpha: 0.20),
            product.color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(product.icon, size: iconSize, color: product.color),
      ),
    );

    if (product.imageUrls.isEmpty) return fallback;
    final idx = imageIndex.clamp(0, product.imageUrls.length - 1);
    return ProductMediaView(
      source: product.imageUrls[idx],
      fit: BoxFit.cover,
      fallback: fallback,
    );
  }
}

class ConditionBadge extends StatelessWidget {
  final ProductCondition condition;
  final String? grade;
  final bool compact;

  const ConditionBadge({
    super.key,
    required this.condition,
    this.grade,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = (grade != null && grade!.isNotEmpty)
        ? '${condition.label} · $grade'
        : condition.label;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: condition.color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: condition.color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: condition.color,
          fontSize: compact ? 9.5 : 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final String heroPrefix;

  const ProductCard({
    super.key,
    required this.product,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final wished = store.isWished(product.id);

    return BentoCard(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ProductDetailPage(product: product, heroPrefix: heroPrefix),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: '$heroPrefix-${product.id}',
                      child: ProductImage(product: product, iconSize: 54),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.discount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: BrandColors.mint,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                '${product.discount}% OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          if (product.batteryHealth != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.68),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.battery_charging_full,
                                    size: 10,
                                    color: BrandColors.mint,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${product.batteryHealth}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => store.toggleWish(product.id),
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (c, a) =>
                              ScaleTransition(scale: a, child: c),
                          child: Icon(
                            wished ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(wished),
                            size: 20,
                            color: wished ? const Color(0xFFFF4D6D) : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    if (!product.inStock)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: BrandColors.danger.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'OUT OF STOCK',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConditionBadge(
                      condition: product.condition,
                      grade: product.grade,
                      compact: true,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.brand,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 11,
                          color: BrandColors.sky,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            'Sold by ${product.sellerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: BrandColors.sky,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${product.rating}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' (${product.reviews})',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                money(product.price),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              if (product.oldPrice > product.price)
                                Text(
                                  money(product.oldPrice),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: cs.onSurfaceVariant,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: product.inStock
                              ? () {
                                  store.addToCart(product.id);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${product.name} added to cart',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                }
                              : null,
                          borderRadius: BorderRadius.circular(11),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: product.inStock
                                  ? BrandColors.blue
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              Icons.add_shopping_cart,
                              size: 16,
                              color: product.inStock
                                  ? Colors.white
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
    );
  }
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final int maxQty;
  final ValueChanged<int> onChanged;

  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChanged,
    this.maxQty = 99,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove, size: 17),
            onPressed: () => onChanged(qty - 1),
          ),
          SizedBox(
            width: 22,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add, size: 17),
            onPressed: qty < maxQty ? () => onChanged(qty + 1) : null,
          ),
        ],
      ),
    );
  }
}

Future<void> showRequestSheet(
  BuildContext context, {
  RequestType initialType = RequestType.sourcing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _RequestFormSheet(initialType: initialType),
  );
}

class _RequestFormSheet extends StatefulWidget {
  final RequestType initialType;
  const _RequestFormSheet({required this.initialType});

  @override
  State<_RequestFormSheet> createState() => _RequestFormSheetState();
}

class _RequestFormSheetState extends State<_RequestFormSheet> {
  late RequestType type = widget.initialType;
  final _deviceCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  String budget = '₹15,000 – ₹30,000';

  static const _budgets = [
    'Under ₹5,000',
    '₹5,000 – ₹15,000',
    '₹15,000 – ₹30,000',
    '₹30,000 – ₹50,000',
    '₹50,000 – ₹1,00,000',
    'Above ₹1,00,000',
  ];

  @override
  void dispose() {
    _deviceCtrl.dispose();
    _detailsCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final store = StoreScope.of(context);
    final user = store.currentUser;
    if (_deviceCtrl.text.trim().isEmpty || _detailsCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter device model and details.')),
      );
      return;
    }

    try {
      await store.addRequest(
        CustomerRequest(
          id: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          type: type,
          customerName: user?.name ?? 'Guest',
          customerPhone: user?.phone ?? '+91 98765 43210',
          city: _cityCtrl.text.trim().isEmpty
              ? 'Not specified'
              : _cityCtrl.text.trim(),
          deviceModel: _deviceCtrl.text.trim(),
          details: _detailsCtrl.text.trim(),
          budget: budget,
          status: RequestStatus.newRequest,
          createdAt: DateTime.now(),
        ),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            type == RequestType.repair
                ? 'Repair request sent to The Mobile Chapter team!'
                : 'Device request sent! We will contact you when stock arrives.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              type == RequestType.repair
                  ? 'Book Mobile Repair'
                  : 'Request a Device',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Sent directly to The Mobile Chapter store admin.',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 14),
            SegmentedButton<RequestType>(
              segments: const [
                ButtonSegment(
                  value: RequestType.sourcing,
                  label: Text('Find a Phone'),
                  icon: Icon(Icons.search),
                ),
                ButtonSegment(
                  value: RequestType.repair,
                  label: Text('Mobile Repair'),
                  icon: Icon(Icons.build_outlined),
                ),
              ],
              selected: {type},
              onSelectionChanged: (s) => setState(() => type = s.first),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _deviceCtrl,
              decoration: InputDecoration(
                labelText: 'Brand & model',
                hintText: type == RequestType.repair
                    ? 'e.g. iPhone 13 screen / battery'
                    : 'e.g. iPhone 14 Pro, Samsung S23',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detailsCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: type == RequestType.repair
                    ? 'Describe the issue'
                    : 'Storage / condition preference',
                hintText: type == RequestType.repair
                    ? 'Broken screen, charging port, battery drain...'
                    : 'Pre-owned Grade A+, 256GB, warranty preferred...',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      hintText: 'e.g. Pune',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: budget,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Budget'),
                    items: _budgets
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => budget = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send_rounded),
                label: const Text('Submit request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
