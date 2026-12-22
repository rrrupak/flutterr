import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';
import 'seller_store_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchCtrl = TextEditingController();
  String query = '';
  String category = 'All';
  ProductCondition? conditionFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final desktop = isDesktopLayout(context);
    final userName = store.currentUser?.name.split(' ').first ?? 'there';

    final items = store.products.where((p) {
      final inCat = category == 'All' || p.category == category;
      final inCond = conditionFilter == null || p.condition == conditionFilter;
      final q = query.trim().toLowerCase();
      final match = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return inCat && inCond && match;
    }).toList();

    return CustomScrollView(
      slivers: [
        // Header Bento Bar + Search (single-row inline toolbar on Desktop)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? 12 : 16,
              desktop ? 16 : 12,
              desktop ? 12 : 16,
              8,
            ),
            child: desktop
                ? BentoCard(
                    enableBlur: true,
                    tint: BrandColors.blue,
                    borderRadius: BorderRadius.circular(24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi $userName 👋',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Quality-checked phones & multi-store deals',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => query = v),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText:
                                  'Search iPhone, Samsung, laptops, stores, earbuds…',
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
                        const SizedBox(width: 12),
                        FilledButton.tonalIcon(
                          onPressed: () => showRequestSheet(
                            context,
                            initialType: RequestType.repair,
                          ),
                          icon: const Icon(Icons.build_outlined, size: 17),
                          label: const Text('Book Repair'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BentoCard(
                        enableBlur: true,
                        tint: BrandColors.blue,
                        borderRadius: BorderRadius.circular(24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            const BrandLogoMark(size: 40),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    BrandInfo.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'Hi $userName · Quality-checked devices',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Book repair / Request phone',
                              onPressed: () => showRequestSheet(
                                context,
                                initialType: RequestType.repair,
                              ),
                              icon: const Icon(Icons.build_circle_outlined),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => query = v),
                        decoration: InputDecoration(
                          hintText: 'Search iPhone, Samsung, laptops, earbuds…',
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
                    ],
                  ),
          ),
        ),

        // Bento Hero Carousel + 2x2 Quick-Action Bento Mosaic
        // (Side-by-side asymmetric grid on Desktop; stacked on Mobile)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: desktop
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      height: 204,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _BannerCarousel(
                              height: 184,
                              viewportFraction: 1.0,
                              onTapBanner: (i) {
                                if (i == 0) {
                                  setState(() {
                                    category = 'Mobiles';
                                    conditionFilter = ProductCondition.preOwned;
                                  });
                                } else if (i == 1) {
                                  setState(() {
                                    category = 'Accessories';
                                    conditionFilter = null;
                                  });
                                } else {
                                  showRequestSheet(
                                    context,
                                    initialType: RequestType.repair,
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 4,
                            child: Column(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _BentoQuickTile(
                                          title: 'Pre-owned',
                                          subtitle: '4-pt inspected',
                                          icon: Icons.phone_iphone,
                                          color: BrandColors.mint,
                                          onTap: () => setState(() {
                                            category = 'Mobiles';
                                            conditionFilter =
                                                ProductCondition.preOwned;
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _BentoQuickTile(
                                          title: 'Brand New',
                                          subtitle: 'Sealed & GST',
                                          icon: Icons.new_releases_outlined,
                                          color: const Color(0xFF818CF8),
                                          onTap: () => setState(() {
                                            category = 'All';
                                            conditionFilter =
                                                ProductCondition.brandNew;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _BentoQuickTile(
                                          title: 'Audio & Watch',
                                          subtitle: 'Buds & watches',
                                          icon: Icons.earbuds,
                                          color: const Color(0xFFF97316),
                                          onTap: () => setState(() {
                                            category = 'Audio';
                                            conditionFilter = null;
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _BentoQuickTile(
                                          title: 'Book Repair',
                                          subtitle: 'Screen & battery',
                                          icon: Icons.build_outlined,
                                          color: BrandColors.sky,
                                          onTap: () => showRequestSheet(
                                            context,
                                            initialType: RequestType.repair,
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
                  )
                : Column(
                    children: [
                      _BannerCarousel(
                        onTapBanner: (i) {
                          if (i == 0) {
                            setState(() {
                              category = 'Mobiles';
                              conditionFilter = ProductCondition.preOwned;
                            });
                          } else if (i == 1) {
                            setState(() {
                              category = 'Accessories';
                              conditionFilter = null;
                            });
                          } else {
                            showRequestSheet(
                              context,
                              initialType: RequestType.repair,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _BentoQuickTile(
                                    title: 'Pre-owned',
                                    subtitle: '4-pt inspected',
                                    icon: Icons.phone_iphone,
                                    color: BrandColors.mint,
                                    onTap: () => setState(() {
                                      category = 'Mobiles';
                                      conditionFilter =
                                          ProductCondition.preOwned;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _BentoQuickTile(
                                    title: 'Brand New',
                                    subtitle: 'Sealed & GST',
                                    icon: Icons.new_releases_outlined,
                                    color: const Color(0xFF818CF8),
                                    onTap: () => setState(() {
                                      category = 'All';
                                      conditionFilter =
                                          ProductCondition.brandNew;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _BentoQuickTile(
                                    title: 'Audio & Watch',
                                    subtitle: 'Buds & smartwatches',
                                    icon: Icons.earbuds,
                                    color: const Color(0xFFF97316),
                                    onTap: () => setState(() {
                                      category = 'Audio';
                                      conditionFilter = null;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _BentoQuickTile(
                                    title: 'Book Repair',
                                    subtitle: 'Screen & battery',
                                    icon: Icons.build_outlined,
                                    color: BrandColors.sky,
                                    onTap: () => showRequestSheet(
                                      context,
                                      initialType: RequestType.repair,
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
          ),
        ),

        // 4-Point Inspection Bento Mini Row
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: kInspectionChecks.map((check) {
                final short = check.split(' ').first;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: BentoCard(
                      tint: BrandColors.mint,
                      borderRadius: BorderRadius.circular(16),
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: BrandColors.mint,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            short,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        // Business Owner Stores Directory (Amazon-style storefronts)
        if (store.sellers.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Verified Business Stores',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${store.sellers.length} sellers',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 112,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                scrollDirection: Axis.horizontal,
                itemCount: store.sellers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final s = store.sellers[i];
                  final count = store.productsForSeller(s.id).length;
                  return SizedBox(
                    width: 230,
                    child: BrandCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SellerStorePage(
                            sellerId: s.id,
                            fallbackName: s.storeName,
                            fallbackCity: s.city,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: s.accentColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: s.accentColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Icon(
                              Icons.storefront_rounded,
                              color: s.accentColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        s.storeName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    if (s.isVerified) ...[
                                      const SizedBox(width: 3),
                                      const Icon(
                                        Icons.verified,
                                        size: 13,
                                        color: BrandColors.mint,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.city} · $count items',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 13,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      s.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      'Visit →',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: BrandColors.sky,
                                      ),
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
                },
              ),
            ),
          ),
        ],

        // Condition filter chips
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('All Conditions'),
                  selected: conditionFilter == null,
                  onSelected: (_) => setState(() => conditionFilter = null),
                ),
                const SizedBox(width: 8),
                ...ProductCondition.values.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: conditionFilter == c,
                      onSelected: (_) => setState(
                        () => conditionFilter = conditionFilter == c ? null : c,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Category chips
        SliverToBoxAdapter(
          child: SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: kCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = kCategories[i];
                return FilterChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                );
              },
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  category == 'All' ? 'Featured & Latest Stock' : category,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${items.length} items',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),

        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 58, color: cs.outline),
                  const SizedBox(height: 10),
                  const Text(
                    'No matching stock right now',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Request your preferred model and our team will source it for you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => showRequestSheet(
                      context,
                      initialType: RequestType.sourcing,
                    ),
                    icon: const Icon(Icons.search),
                    label: const Text('Request this device'),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              desktop ? 12 : 18,
              4,
              desktop ? 12 : 18,
              16,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: desktop ? 268 : 235,
                mainAxisSpacing: desktop ? 16 : 14,
                crossAxisSpacing: desktop ? 16 : 14,
                childAspectRatio: desktop ? 0.65 : 0.58,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => ProductCard(product: items[i], heroPrefix: 'home'),
                childCount: items.length,
              ),
            ),
          ),

        // Bottom Bento Split Action Tiles (clearance for floating nav bar)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
            child: Row(
              children: [
                Expanded(
                  child: BentoCard(
                    tint: BrandColors.blue,
                    padding: const EdgeInsets.all(16),
                    onTap: () => showRequestSheet(
                      context,
                      initialType: RequestType.sourcing,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: BrandColors.blue.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.phone_android,
                            color: BrandColors.sky,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Request a Phone',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tell us your model & budget',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BentoCard(
                    tint: BrandColors.warning,
                    padding: const EdgeInsets.all(16),
                    onTap: () => showRequestSheet(
                      context,
                      initialType: RequestType.repair,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: BrandColors.warning.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.build_outlined,
                            color: BrandColors.warning,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Book Repair',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Screen, battery & diagnostics',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BentoQuickTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _BentoQuickTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BentoCard(
      tint: color,
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  final ValueChanged<int> onTapBanner;
  final double height;
  final double viewportFraction;
  const _BannerCarousel({
    required this.onTapBanner,
    this.height = 186,
    this.viewportFraction = 0.92,
  });

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  late final _controller = PageController(
    viewportFraction: widget.viewportFraction,
  );
  Timer? _timer;
  int _page = 0;

  static const _banners = [
    (
      'Second-hand phones.\nFirst-class quality.',
      'Quality-checked iPhones & Androids at fair prices.',
      'Shop Pre-owned',
      Icons.phone_iphone,
      [Color(0xFF1849C9), Color(0xFF2F7BFF)],
    ),
    (
      'Audio, Watches &\nAccessories',
      'Use code CHAPTER10 for 10% off your order.',
      'Explore Accessories',
      Icons.earbuds,
      [Color(0xFF0E7490), Color(0xFF2F7BFF)],
    ),
    (
      'Need Mobile Repair\nor Custom Stock?',
      'Direct quote from The Mobile Chapter team.',
      'Book Now',
      Icons.build_circle_outlined,
      [Color(0xFF312E81), Color(0xFF3C5BFF)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return GestureDetector(
                onTap: () => widget.onTapBanner(i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: b.$5,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: BrandColors.sky.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.$1,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                height: 1.18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              b.$2,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                b.$3,
                                style: TextStyle(
                                  color: b.$5.first,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(b.$4, size: 74, color: Colors.white24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: _page == i ? 22 : 6,
              decoration: BoxDecoration(
                color: _page == i ? BrandColors.sky : BrandColors.borderDark,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
