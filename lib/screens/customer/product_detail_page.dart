import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';
import 'checkout_payment_page.dart';
import 'seller_store_page.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final String heroPrefix;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.heroPrefix,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _galleryCtrl = PageController();
  int galleryPage = 0;
  int colorIndex = 0;
  int qty = 1;

  @override
  void dispose() {
    _galleryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    // Read live version so admin stock/price edits appear instantly.
    final p = store.byIdOrNull(widget.product.id) ?? widget.product;
    final cs = Theme.of(context).colorScheme;
    final wished = store.isWished(p.id);
    final desktop = isDesktopLayout(context);

    if (qty > p.stock && p.stock > 0) {
      qty = p.stock;
    }

    final gallery = p.imageUrls.length <= 1
        ? Hero(
            tag: '${widget.heroPrefix}-${p.id}',
            child: ProductImage(product: p, iconSize: desktop ? 160 : 120),
          )
        : Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _galleryCtrl,
                itemCount: p.imageUrls.length,
                onPageChanged: (i) => setState(() => galleryPage = i),
                itemBuilder: (_, i) {
                  final img = ProductImage(
                    product: p,
                    iconSize: desktop ? 160 : 120,
                    imageIndex: i,
                  );
                  return i == 0
                      ? Hero(tag: '${widget.heroPrefix}-${p.id}', child: img)
                      : img;
                },
              ),
              Positioned(
                bottom: desktop ? 16 : 34,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    p.imageUrls.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 7,
                      width: galleryPage == i ? 22 : 7,
                      decoration: BoxDecoration(
                        color: galleryPage == i
                            ? BrandColors.sky
                            : Colors.white54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );

    if (desktop) {
      final seller = store.sellerById(p.sellerId);
      final storeName = seller?.storeName ?? p.sellerName;
      final city = seller?.city ?? p.sellerCity;
      final ownerName = seller?.ownerName ?? 'Verified Owner';
      final rating = seller?.rating ?? 4.8;
      final accent = seller?.accentColor ?? BrandColors.blue;
      final sellerCount = store.productsForSeller(p.sellerId).length;

      return Scaffold(
        appBar: AppBar(
          title: Text('${p.brand} · ${p.name}'),
          actions: [
            IconButton(
              tooltip: 'Share product',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => shareContent(
                context,
                subject: p.name,
                text:
                    '${p.name} (${p.condition.label}) for ${money(p.price)} — Sold by ${p.sellerName} on The Mobile Chapter: https://the-mobile-chapter-app.web.app',
              ),
            ),
            IconButton(
              icon: Icon(
                wished ? Icons.favorite : Icons.favorite_border,
                color: wished ? const Color(0xFFFF4D6D) : null,
              ),
              onPressed: () => store.toggleWish(p.id),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: BentoBackdrop(
          primaryGlow: p.color,
          secondaryGlow: BrandColors.mint,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1260),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Large Glass Gallery + Thumbnails
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          BentoCard(
                            borderRadius: BorderRadius.circular(30),
                            child: SizedBox(
                              height: 440,
                              width: double.infinity,
                              child: gallery,
                            ),
                          ),
                          if (p.imageUrls.length > 1) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 76,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: p.imageUrls.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (_, i) => GestureDetector(
                                  onTap: () {
                                    _galleryCtrl.animateToPage(
                                      i,
                                      duration:
                                          const Duration(milliseconds: 250),
                                      curve: Curves.easeInOut,
                                    );
                                    setState(() => galleryPage = i);
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: galleryPage == i
                                              ? BrandColors.sky
                                              : Colors.transparent,
                                          width: 2.2,
                                        ),
                                      ),
                                      child: ProductImage(
                                        product: p,
                                        imageIndex: i,
                                        iconSize: 28,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Right Column: Amazon-style Info, Actions & Seller Card
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BentoCard(
                            enableBlur: true,
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ConditionBadge(
                                      condition: p.condition,
                                      grade: p.grade,
                                    ),
                                    if (p.batteryHealth != null)
                                      _InfoChip(
                                        icon: Icons.battery_charging_full,
                                        label: 'Battery ${p.batteryHealth}%',
                                        color: BrandColors.mint,
                                      ),
                                    _InfoChip(
                                      icon: Icons.verified_user_outlined,
                                      label: '${p.warrantyMonths} mo warranty',
                                      color: BrandColors.sky,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  p.brand.toUpperCase(),
                                  style: const TextStyle(
                                    letterSpacing: 1.2,
                                    fontSize: 12,
                                    color: BrandColors.sky,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p.name,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      money(p.price),
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    if (p.oldPrice > p.price) ...[
                                      const SizedBox(width: 12),
                                      Text(
                                        money(p.oldPrice),
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: cs.onSurfaceVariant,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${p.discount}% OFF',
                                        style: const TextStyle(
                                          color: BrandColors.mint,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  p.inStock
                                      ? '${p.stock} in stock · EMI from ${money(p.price / 6)}/mo'
                                      : 'Currently out of stock',
                                  style: TextStyle(
                                    color: p.inStock
                                        ? BrandColors.mint
                                        : BrandColors.danger,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                // Inline Desktop Purchase Row
                                Row(
                                  children: [
                                    QtyStepper(
                                      qty: qty,
                                      maxQty: p.stock > 0 ? p.stock : 1,
                                      onChanged: (v) =>
                                          setState(() => qty = v < 1 ? 1 : v),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: p.inStock
                                            ? () {
                                                store.addToCart(p.id, qty);
                                                ScaffoldMessenger.of(context)
                                                  ..hideCurrentSnackBar()
                                                  ..showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Added $qty × ${p.name} to cart',
                                                      ),
                                                    ),
                                                  );
                                              }
                                            : null,
                                        icon: const Icon(
                                          Icons.add_shopping_cart,
                                          size: 18,
                                        ),
                                        label: const Text('Add to Cart'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: p.inStock
                                            ? () {
                                                store.addToCart(p.id, qty);
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const CheckoutPaymentPage(),
                                                  ),
                                                );
                                              }
                                            : null,
                                        child: Text(
                                          'Buy • ${money(p.price * qty)}',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Seller Card
                          BentoCard(
                            tint: accent,
                            padding: const EdgeInsets.all(16),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SellerStorePage(
                                  sellerId: p.sellerId,
                                  fallbackName: storeName,
                                  fallbackCity: city,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.storefront_rounded,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Sold by $storeName',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: BrandColors.sky,
                                        ),
                                      ),
                                      Text(
                                        '$ownerName · $city · ★ ${rating.toStringAsFixed(1)} · $sellerCount items',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  'Visit Store →',
                                  style: TextStyle(
                                    color: BrandColors.sky,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          BentoCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Description & Specs',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p.description,
                                  style: TextStyle(
                                    height: 1.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ...p.specs.entries.map(
                                  (e) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 140,
                                          child: Text(
                                            e.key,
                                            style: TextStyle(
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
            ),
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: cs.surface.withValues(alpha: 0.9),
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: CircleAvatar(
              backgroundColor: cs.surface.withValues(alpha: 0.9),
              child: IconButton(
                tooltip: 'Share product',
                icon: const Icon(Icons.share_outlined, size: 20),
                onPressed: () => shareContent(
                  context,
                  subject: p.name,
                  text:
                      '${p.name} (${p.condition.label}) for ${money(p.price)} — Sold by ${p.sellerName} on The Mobile Chapter: https://the-mobile-chapter-app.web.app',
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: cs.surface.withValues(alpha: 0.9),
              child: IconButton(
                icon: Icon(
                  wished ? Icons.favorite : Icons.favorite_border,
                  color: wished ? const Color(0xFFFF4D6D) : null,
                ),
                onPressed: () => store.toggleWish(p.id),
              ),
            ),
          ),
        ],
      ),
      body: BentoBackdrop(
        primaryGlow: p.color,
        secondaryGlow: BrandColors.mint,
        child: Column(
        children: [
          SizedBox(
            height: 300,
            width: double.infinity,
            child: p.imageUrls.length <= 1
                ? Hero(
                    tag: '${widget.heroPrefix}-${p.id}',
                    child: ProductImage(product: p, iconSize: 120),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _galleryCtrl,
                        itemCount: p.imageUrls.length,
                        onPageChanged: (i) => setState(() => galleryPage = i),
                        itemBuilder: (_, i) {
                          final img = ProductImage(
                            product: p,
                            iconSize: 120,
                            imageIndex: i,
                          );
                          return i == 0
                              ? Hero(
                                  tag: '${widget.heroPrefix}-${p.id}',
                                  child: img,
                                )
                              : img;
                        },
                      ),
                      Positioned(
                        bottom: 34,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            p.imageUrls.length,
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              height: 7,
                              width: galleryPage == i ? 22 : 7,
                              decoration: BoxDecoration(
                                color: galleryPage == i
                                    ? BrandColors.sky
                                    : Colors.white54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              transform: Matrix4.translationValues(0, -24, 0),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.90),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ConditionBadge(condition: p.condition, grade: p.grade),
                        if (p.batteryHealth != null)
                          _InfoChip(
                            icon: Icons.battery_charging_full,
                            label: 'Battery ${p.batteryHealth}%',
                            color: BrandColors.mint,
                          ),
                        _InfoChip(
                          icon: Icons.verified_user_outlined,
                          label: '${p.warrantyMonths} mo warranty',
                          color: BrandColors.sky,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.brand.toUpperCase(),
                                style: const TextStyle(
                                  letterSpacing: 1.2,
                                  fontSize: 11.5,
                                  color: BrandColors.sky,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 17,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${p.rating}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.inStock
                          ? '${p.stock} in stock · ${p.reviews} verified reviews'
                          : 'Currently out of stock',
                      style: TextStyle(
                        color: p.inStock ? BrandColors.mint : BrandColors.danger,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          money(p.price),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (p.oldPrice > p.price) ...[
                          const SizedBox(width: 10),
                          Text(
                            money(p.oldPrice),
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${p.discount}% off',
                            style: const TextStyle(
                              color: BrandColors.mint,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No-Cost EMI starts from ${money(p.price / 6)}/month',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (p.options.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Finish / Color',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: List.generate(p.options.length, (i) {
                          final sel = i == colorIndex;
                          return GestureDetector(
                            onTap: () => setState(() => colorIndex = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: sel
                                      ? BrandColors.sky
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: p.options[i],
                                child: sel
                                    ? Icon(
                                        Icons.check,
                                        size: 15,
                                        color: p.options[i].computeLuminance() > 0.5
                                            ? Colors.black
                                            : Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 16),
                    // 2x2 Bento Quick-Specs Grid
                    Row(
                      children: [
                        Expanded(
                          child: BentoCard(
                            tint: p.condition.color,
                            borderRadius: BorderRadius.circular(18),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Condition',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${p.condition.label} · ${p.grade}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: p.condition.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BentoCard(
                            tint: BrandColors.mint,
                            borderRadius: BorderRadius.circular(18),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.batteryHealth != null ? 'Battery Health' : 'Warranty',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  p.batteryHealth != null
                                      ? '${p.batteryHealth}% Verified'
                                      : '${p.warrantyMonths} Months',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: BrandColors.mint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Amazon-style "Sold by" Business Owner card
                    Builder(
                      builder: (context) {
                        final seller = store.sellerById(p.sellerId);
                        final storeName = seller?.storeName ?? p.sellerName;
                        final city = seller?.city ?? p.sellerCity;
                        final ownerName = seller?.ownerName ?? 'Verified Owner';
                        final rating = seller?.rating ?? 4.8;
                        final accent = seller?.accentColor ?? BrandColors.blue;
                        final count = store.productsForSeller(p.sellerId).length;
                        return BrandCard(
                          padding: const EdgeInsets.all(14),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SellerStorePage(
                                sellerId: p.sellerId,
                                fallbackName: storeName,
                                fallbackCity: city,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Icon(
                                  Icons.storefront_rounded,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Text(
                                          'Sold by ',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: BrandColors.textMuted,
                                          ),
                                        ),
                                        Flexible(
                                          child: Text(
                                            storeName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: BrandColors.sky,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          size: 14,
                                          color: BrandColors.mint,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$ownerName · $city · ★ ${rating.toStringAsFixed(1)} · $count products',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: BrandColors.sky,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    BrandCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quality Inspection Checklist',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: kInspectionChecks.map((check) {
                              final ok = p.checksPassed.contains(check);
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    ok
                                        ? Icons.check_circle
                                        : Icons.info_outline,
                                    size: 16,
                                    color: ok
                                        ? BrandColors.mint
                                        : BrandColors.warning,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    check,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.description,
                      style: TextStyle(
                        height: 1.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (p.specs.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text(
                        'Specifications',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...p.specs.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 124,
                                child: Text(
                                  e.key,
                                  style: TextStyle(color: cs.onSurfaceVariant),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  e.value,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              QtyStepper(
                qty: qty,
                maxQty: p.stock > 0 ? p.stock : 1,
                onChanged: (v) => setState(() => qty = v < 1 ? 1 : v),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: p.inStock
                      ? () {
                          store.addToCart(p.id, qty);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('Added $qty × ${p.name} to cart'),
                              ),
                            );
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Add'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: p.inStock
                      ? () {
                          store.addToCart(p.id, qty);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CheckoutPaymentPage(),
                            ),
                          );
                        }
                      : null,
                  child: Text('Buy • ${money(p.price * qty)}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
