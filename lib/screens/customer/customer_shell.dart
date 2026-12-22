import 'package:flutter/material.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import 'home_page.dart';
import 'wishlist_page.dart';
import 'cart_page.dart';
import 'customer_account_page.dart';

class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final index = store.customerTabIndex;
    final desktop = isDesktopLayout(context);
    final pages = [
      const HomePage(),
      const WishlistPage(),
      CartPage(onExploreTap: () => store.setCustomerTab(0)),
      CustomerAccountPage(onOpenOrdersTab: () => store.setCustomerTab(3)),
    ];

    if (desktop) {
      return Scaffold(
        body: BentoBackdrop(
          child: Row(
            children: [
              BentoSideRail(
                title: BrandInfo.name,
                subtitle: store.currentUser?.name ?? 'Customer Store',
                selectedIndex: index,
                onSelect: store.setCustomerTab,
                onSignOut: store.logout,
                items: [
                  const BentoSideNavItem(
                    icon: Icons.storefront_outlined,
                    selectedIcon: Icons.storefront,
                    label: 'Shop',
                  ),
                  BentoSideNavItem(
                    icon: Icons.favorite_border,
                    selectedIcon: Icons.favorite,
                    label: 'Wishlist',
                    badgeCount: store.wishlist.length,
                  ),
                  BentoSideNavItem(
                    icon: Icons.shopping_cart_outlined,
                    selectedIcon: Icons.shopping_cart,
                    label: 'Cart',
                    badgeCount: store.cartCount,
                  ),
                  BentoSideNavItem(
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person,
                    label: 'Account & Orders',
                    badgeCount: store.myOrders.length,
                  ),
                ],
                footer: BentoCard(
                  tint: BrandColors.mint,
                  borderRadius: BorderRadius.circular(18),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.verified, size: 15, color: BrandColors.mint),
                          SizedBox(width: 6),
                          Text(
                            'Customer Support',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${BrandInfo.phoneDisplay}\n${BrandInfo.instagramHandle}',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: index, children: pages),
        ),
      ),
      bottomNavigationBar: BentoNavBar(
        selectedIndex: index,
        onDestinationSelected: store.setCustomerTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${store.wishlist.length}'),
              isLabelVisible: store.wishlist.isNotEmpty,
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: const Icon(Icons.favorite),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${store.cartCount}'),
              isLabelVisible: store.cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${store.myOrders.length}'),
              isLabelVisible: store.myOrders.isNotEmpty,
              child: const Icon(Icons.person_outline),
            ),
            selectedIcon: const Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
