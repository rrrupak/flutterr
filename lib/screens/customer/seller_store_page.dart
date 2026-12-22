import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';

/// Amazon-style public storefront for a single Business Owner.
class SellerStorePage extends StatefulWidget {
  final String sellerId;
  final String fallbackName;
  final String fallbackCity;

  const SellerStorePage({
    super.key,
    required this.sellerId,
    this.fallbackName = 'Seller Store',
    this.fallbackCity = 'India',
  });

  @override
  State<SellerStorePage> createState() => _SellerStorePageState();
}

class _SellerStorePageState extends State<SellerStorePage> {
  final _searchCtrl = TextEditingController();
  String query = '';
  String category = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final seller = store.sellerById(widget.sellerId) ??
        SellerProfile(
          id: widget.sellerId,
          ownerName: 'Store Owner',
          storeName: widget.fallbackName,
          bio: 'Verified business seller on The Mobile Chapter marketplace.',
          city: widget.fallbackCity,
          phone: BrandInfo.phoneDisplay,
          rating: 4.8,
          isVerified: true,
          createdAt: DateTime.now(),
        );

    final storeProducts = store.productsForSeller(seller.id);
    final filtered = storeProducts.where((p) {
      final inCat = category == 'All' || p.category == category;
      final q = query.trim().toLowerCase();
      final match = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      return inCat && match;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(seller.storeName),
        actions: [
          IconButton(
            tooltip: 'Share store',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => shareContent(
              context,
              subject: seller.storeName,
              text:
                  'Check out ${seller.storeName} (${seller.city}) on The Mobile Chapter — https://the-mobile-chapter-app.web.app',
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: BentoBackdrop(
        primaryGlow: seller.accentColor,
        secondaryGlow: BrandColors.sky,
        child: CustomScrollView(
        slivers: [
          // Seller Hero Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [
                      seller.accentColor.withValues(alpha: 0.92),
                      const Color(0xFF0F172A),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: seller.accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      seller.storeName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  if (seller.isVerified) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified,
                                      color: BrandColors.mint,
                                      size: 19,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Owner: ${seller.ownerName} · ${seller.city}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (seller.bio.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        seller.bio,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _BannerPill(
                          icon: Icons.star_rounded,
                          text: '${seller.rating.toStringAsFixed(1)} rating',
                          color: Colors.amber,
                        ),
                        _BannerPill(
                          icon: Icons.inventory_2_outlined,
                          text: '${storeProducts.length} products',
                          color: BrandColors.sky,
                        ),
                        _BannerPill(
                          icon: Icons.location_on_outlined,
                          text: seller.city,
                          color: BrandColors.mint,
                        ),
                        if (seller.gstNumber != null &&
                            seller.gstNumber!.isNotEmpty)
                          _BannerPill(
                            icon: Icons.receipt_long_outlined,
                            text: 'GST: ${seller.gstNumber}',
                            color: Colors.white,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                            onPressed: () => launchExternalLink(
                              context,
                              'tel:${seller.phone.replaceAll(' ', '')}',
                              fallbackCopyValue: seller.phone,
                              label: 'Seller phone',
                            ),
                            icon: const Icon(Icons.phone_outlined, size: 17),
                            label: Text(
                              seller.phone.isEmpty
                                  ? 'Contact Store'
                                  : seller.phone,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: BrandColors.textPrimary,
                          ),
                          onPressed: () => showRequestSheet(
                            context,
                            initialType: RequestType.sourcing,
                          ),
                          icon: const Icon(Icons.chat_outlined, size: 17),
                          label: const Text('Ask Seller'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search + Categories within this store
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: 'Search inside ${seller.storeName}…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => query = '');
                          },
                        ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                scrollDirection: Axis.horizontal,
                itemCount: kCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = kCategories[i];
                  return ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (_) => setState(() => category = c),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Products from ${seller.storeName} (${filtered.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Column(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 54, color: cs.outline),
                    const SizedBox(height: 10),
                    const Text(
                      'No matching products in this store yet',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 235,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.58,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => ProductCard(
                    product: filtered[i],
                    heroPrefix: 'seller-${seller.id}',
                  ),
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}

class _BannerPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _BannerPill({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
