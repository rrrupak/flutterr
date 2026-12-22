import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../customer/seller_store_page.dart';
import 'admin_products_page.dart';

class AdminDashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const AdminDashboardPage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final desktop = isDesktopLayout(context);

    final seller = store.currentSellerProfile;
    final myProducts = store.managedProducts;
    final myOrders = store.managedOrders;
    final totalOrders = myOrders.length;
    final pendingOrders =
        myOrders.where((o) => o.status == OrderStatus.pending).length;
    final newRequests =
        store.requests.where((r) => r.status == RequestStatus.newRequest).length;

    final heroCard = Container(
      padding: EdgeInsets.all(desktop ? 24 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: [
            seller?.accentColor ?? const Color(0xFF1D4ED8),
            const Color(0xFF1E3A8A),
            const Color(0xFF0F172A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: BrandColors.sky.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              LiveStatusPill(
                label: store.isAdmin ? 'ADMIN · ALL STORES' : 'STORE LIVE',
              ),
              if (seller != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () =>
                      _showStoreProfileEditor(context, store, seller),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit Store'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (seller != null) ...[
            Text(
              seller.storeName,
              style: TextStyle(
                color: Colors.white,
                fontSize: desktop ? 22 : 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '${seller.ownerName} · ${seller.city} · ${seller.phone}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            store.isAdmin ? 'Marketplace Revenue' : 'My Store Revenue',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            money(store.managedRevenue),
            style: TextStyle(
              color: Colors.white,
              fontSize: desktop ? 34 : 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: BrandColors.deepBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                onPressed: () => showProductEditorSheet(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Product'),
              ),
              if (seller != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SellerStorePage(
                        sellerId: seller.id,
                        fallbackName: seller.storeName,
                        fallbackCity: seller.city,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.storefront_outlined, size: 17),
                  label: const Text('Preview Storefront'),
                ),
              if (store.isAdmin &&
                  store.isFirebaseConnected &&
                  store.products.isEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () async {
                    await store.seedDemoMarketplaceNow();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Multi-vendor sample stores & catalog uploaded!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                  label: const Text('Seed Stores'),
                ),
            ],
          ),
        ],
      ),
    );

    final kpiGrid = GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: desktop ? 1.85 : 1.45,
      children: [
        _KpiCard(
          label: 'Active Listings',
          value: '${myProducts.length}',
          sub: '${store.lowStockCount} low · ${store.outOfStockCount} out',
          icon: Icons.inventory_2_outlined,
          color: BrandColors.sky,
          onTap: () => onNavigate(1),
        ),
        _KpiCard(
          label: 'Total Orders',
          value: '$totalOrders',
          sub: '$pendingOrders pending approval',
          icon: Icons.receipt_long_outlined,
          color: BrandColors.mint,
          onTap: () => onNavigate(2),
        ),
        _KpiCard(
          label: 'Open Requests',
          value: '$newRequests',
          sub: 'Repairs & phone sourcing',
          icon: Icons.build_outlined,
          color: BrandColors.warning,
          onTap: () => onNavigate(3),
        ),
        _KpiCard(
          label: 'Pre-owned Stock',
          value:
              '${myProducts.where((p) => p.condition == ProductCondition.preOwned).length}',
          sub: '4-point verified',
          icon: Icons.verified_outlined,
          color: const Color(0xFF818CF8),
          onTap: () => onNavigate(1),
        ),
      ],
    );

    final categoryChart = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Inventory by Category',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        BrandCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: kCategories.where((c) => c != 'All').map((cat) {
              final count = myProducts.where((p) => p.category == cat).length;
              final ratio = myProducts.isEmpty
                  ? 0.0
                  : (count / myProducts.length).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(cat, style: const TextStyle(fontSize: 13)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          color: BrandColors.blue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );

    final recentOrders = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Orders',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: () => onNavigate(2),
              child: const Text('Manage all'),
            ),
          ],
        ),
        ...myOrders.take(desktop ? 5 : 3).map(
          (o) => BrandCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            onTap: () => onNavigate(2),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: o.status.color.withValues(alpha: 0.16),
                  child: Icon(
                    Icons.shopping_bag,
                    color: o.status.color,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${o.customerName} · ${o.id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        '${o.paymentMethod.title} · ${o.status.label}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  money(o.total),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        desktop ? 14 : 18,
        16,
        desktop ? 14 : 18,
        desktop ? 32 : 108,
      ),
      children: [
        if (!desktop) ...[
          // Mobile Top Admin Bar
          Row(
            children: [
              const BrandLogoMark(size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.isAdmin
                          ? 'Platform Admin Portal'
                          : 'Business Owner Portal',
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      seller?.storeName ?? BrandInfo.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sign out',
                onPressed: store.logout,
                icon: const Icon(Icons.logout, color: BrandColors.danger),
              ),
            ],
          ),
          const SizedBox(height: 16),
          heroCard,
          const SizedBox(height: 16),
          kpiGrid,
          const SizedBox(height: 18),
          categoryChart,
          const SizedBox(height: 18),
          recentOrders,
        ] else ...[
          // Desktop Widescreen Bento Command Center
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: heroCard),
              const SizedBox(width: 16),
              Expanded(flex: 6, child: kpiGrid),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: categoryChart),
              const SizedBox(width: 16),
              Expanded(flex: 6, child: recentOrders),
            ],
          ),
        ],
      ],
    );
  }
}

Future<void> _showStoreProfileEditor(
  BuildContext context,
  AppStore store,
  SellerProfile seller,
) {
  final storeNameCtrl = TextEditingController(text: seller.storeName);
  final ownerCtrl = TextEditingController(text: seller.ownerName);
  final cityCtrl = TextEditingController(text: seller.city);
  final phoneCtrl = TextEditingController(text: seller.phone);
  final bioCtrl = TextEditingController(text: seller.bio);
  final gstCtrl = TextEditingController(text: seller.gstNumber ?? '');
  int colorHex = seller.accentColorHex;
  const swatches = [
    0xFF2F7BFF,
    0xFF3CF0B5,
    0xFFF97316,
    0xFF818CF8,
    0xFFEC4899,
    0xFF0EA5E9,
  ];

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModal) => Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          16,
          18,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Business Store Profile',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: storeNameCtrl,
                decoration: const InputDecoration(labelText: 'Store Name *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ownerCtrl,
                decoration: const InputDecoration(labelText: 'Owner Name *'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(labelText: 'City *'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone *'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bioCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Store Bio / Tagline'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gstCtrl,
                decoration: const InputDecoration(
                  labelText: 'GST / Business ID (optional)',
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Store Banner Color',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: swatches.map((hex) {
                  final sel = colorHex == hex;
                  return GestureDetector(
                    onTap: () => setModal(() => colorHex = hex),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: sel ? Colors.white : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: Color(hex),
                        child: sel
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final updated = seller.copyWith(
                      storeName: storeNameCtrl.text.trim(),
                      ownerName: ownerCtrl.text.trim(),
                      city: cityCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      bio: bioCtrl.text.trim(),
                      gstNumber: gstCtrl.text.trim().isEmpty
                          ? null
                          : gstCtrl.text.trim(),
                      accentColorHex: colorHex,
                    );
                    await store.saveSellerProfile(updated);
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Store profile updated across all listings!'),
                        ),
                      );
                    }
                  },
                  child: const Text('Save Store Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BrandCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
