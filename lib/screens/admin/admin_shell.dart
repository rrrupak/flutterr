import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import 'admin_dashboard_page.dart';
import 'admin_products_page.dart';
import 'admin_orders_page.dart';
import 'admin_requests_page.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final desktop = isDesktopLayout(context);
    final seller = store.currentSellerProfile;
    final pendingOrders = store.managedOrders
        .where((o) => o.status == OrderStatus.pending)
        .length;
    final newRequests =
        store.requests.where((r) => r.status == RequestStatus.newRequest).length;

    final pages = [
      AdminDashboardPage(
        onNavigate: (tab) => setState(() => index = tab),
      ),
      const AdminProductsPage(),
      const AdminOrdersPage(),
      const AdminRequestsPage(),
    ];

    if (desktop) {
      return Scaffold(
        body: BentoBackdrop(
          primaryGlow: BrandColors.indigo,
          secondaryGlow: BrandColors.mint,
          child: Row(
            children: [
              BentoSideRail(
                title: seller?.storeName ?? BrandInfo.name,
                subtitle: store.isAdmin ? 'Platform Admin' : 'Business Owner',
                accent: BrandColors.mint,
                selectedIndex: index,
                onSelect: (i) => setState(() => index = i),
                onSignOut: store.logout,
                items: [
                  const BentoSideNavItem(
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard,
                    label: 'Command Center',
                  ),
                  BentoSideNavItem(
                    icon: Icons.inventory_2_outlined,
                    selectedIcon: Icons.inventory_2,
                    label: 'Product Showcase',
                    badgeCount: store.managedProducts.length,
                  ),
                  BentoSideNavItem(
                    icon: Icons.receipt_long_outlined,
                    selectedIcon: Icons.receipt_long,
                    label: 'Orders & Payments',
                    badgeCount: pendingOrders,
                  ),
                  BentoSideNavItem(
                    icon: Icons.build_outlined,
                    selectedIcon: Icons.build,
                    label: 'Repairs & Requests',
                    badgeCount: newRequests,
                  ),
                ],
                footer: seller == null
                    ? null
                    : BentoCard(
                        tint: seller.accentColor,
                        borderRadius: BorderRadius.circular(18),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              seller.ownerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${seller.city} · ${seller.phone}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1380),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: IndexedStack(index: index, children: pages),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: BentoBackdrop(
        primaryGlow: BrandColors.indigo,
        secondaryGlow: BrandColors.mint,
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: index, children: pages),
        ),
      ),
      bottomNavigationBar: BentoNavBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$pendingOrders'),
              isLabelVisible: pendingOrders > 0,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: const Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$newRequests'),
              isLabelVisible: newRequests > 0,
              child: const Icon(Icons.build_outlined),
            ),
            selectedIcon: const Icon(Icons.build),
            label: 'Requests',
          ),
        ],
      ),
    );
  }
}
