// TechMart — Flutter e-commerce app for mobiles, laptops & accessories.
// No third-party packages. Put this file at lib/main.dart.
//
// UI/UX features: Material 3, light/dark mode, auto-playing banner carousel,
// live search, category chips, Hero transitions, wishlist, cart badge,
// quantity steppers, swipe-to-remove with Undo, coupon code (try SAVE10),
// free-delivery progress bar, animated checkout success, empty states.

import 'dart:async';
import 'package:flutter/material.dart';

// ───────────────────────── Helpers ─────────────────────────

const String kCurrency = '₹'; // change to '\$' etc.

String money(num v) {
  final s = v.round().toString();
  // Indian digit grouping (1,29,999). For 1,299,999 style use r'(\d)(?=(\d{3})+$)'.
  final r = s.replaceAllMapped(
      RegExp(r'(\d)(?=(\d\d)+\d$)'), (m) => '${m[1]},');
  return '$kCurrency$r';
}

// ───────────────────────── Models ─────────────────────────

class Product {
  final String id, name, brand, category, description;
  final double price, oldPrice, rating;
  final int reviews;
  final IconData icon;
  final Color color;
  final Map<String, String> specs;
  final List<Color> options;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.icon,
    required this.color,
    required this.specs,
    required this.options,
  });

  int get discount => ((1 - price / oldPrice) * 100).round();
}

final List<Product> kProducts = [
  const Product(
    id: 'm1',
    name: 'Galaxy S24 Ultra',
    brand: 'Samsung',
    category: 'Mobiles',
    description:
        'Flagship smartphone with a 200MP camera, built-in S Pen and a brilliant 6.8" Dynamic AMOLED display.',
    price: 119999,
    oldPrice: 134999,
    rating: 4.7,
    reviews: 2381,
    icon: Icons.smartphone,
    color: Color(0xFF6366F1),
    specs: {
      'Display': '6.8" QHD+ AMOLED',
      'Chip': 'Snapdragon 8 Gen 3',
      'RAM / Storage': '12GB / 256GB',
      'Battery': '5000 mAh'
    },
    options: [Color(0xFF1F2937), Color(0xFFA78BFA), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'm2',
    name: 'iPhone 15 Pro',
    brand: 'Apple',
    category: 'Mobiles',
    description:
        'Titanium design, A17 Pro chip and a pro-grade camera system with a customizable Action button.',
    price: 134900,
    oldPrice: 144900,
    rating: 4.8,
    reviews: 4120,
    icon: Icons.phone_iphone,
    color: Color(0xFF0EA5E9),
    specs: {
      'Display': '6.1" Super Retina XDR',
      'Chip': 'A17 Pro',
      'RAM / Storage': '8GB / 256GB',
      'Battery': '3274 mAh'
    },
    options: [Color(0xFF9CA3AF), Color(0xFF1E3A8A), Color(0xFFF5F5F4)],
  ),
  const Product(
    id: 'm3',
    name: 'Pixel 8',
    brand: 'Google',
    category: 'Mobiles',
    description:
        'Clean Android, brilliant AI-powered camera features and 7 years of OS updates.',
    price: 62999,
    oldPrice: 75999,
    rating: 4.5,
    reviews: 980,
    icon: Icons.smartphone,
    color: Color(0xFF10B981),
    specs: {
      'Display': '6.2" OLED 120Hz',
      'Chip': 'Tensor G3',
      'RAM / Storage': '8GB / 128GB',
      'Battery': '4575 mAh'
    },
    options: [Color(0xFF111827), Color(0xFF6EE7B7)],
  ),
  const Product(
    id: 'l1',
    name: 'MacBook Air M3',
    brand: 'Apple',
    category: 'Laptops',
    description:
        'Impossibly thin and fanless, with all-day battery life and the blazing fast M3 chip.',
    price: 114900,
    oldPrice: 124900,
    rating: 4.9,
    reviews: 1760,
    icon: Icons.laptop_mac,
    color: Color(0xFF64748B),
    specs: {
      'Display': '13.6" Liquid Retina',
      'Chip': 'Apple M3',
      'RAM / Storage': '8GB / 256GB',
      'Battery': 'Up to 18 hrs'
    },
    options: [Color(0xFF9CA3AF), Color(0xFF1F2937), Color(0xFFFDE68A)],
  ),
  const Product(
    id: 'l2',
    name: 'Dell XPS 14',
    brand: 'Dell',
    category: 'Laptops',
    description:
        'Premium creator laptop with an edge-to-edge OLED display and powerful Intel Core Ultra performance.',
    price: 149990,
    oldPrice: 169990,
    rating: 4.6,
    reviews: 642,
    icon: Icons.laptop_chromebook,
    color: Color(0xFF0F766E),
    specs: {
      'Display': '14.5" 3.2K OLED',
      'CPU': 'Intel Core Ultra 7',
      'RAM / Storage': '16GB / 512GB',
      'Battery': '69.5 Wh'
    },
    options: [Color(0xFFD1D5DB), Color(0xFF374151)],
  ),
  const Product(
    id: 'l3',
    name: 'ROG Zephyrus G14',
    brand: 'ASUS',
    category: 'Laptops',
    description:
        'Compact gaming powerhouse with a Ryzen 9 processor, RTX graphics and a 120Hz OLED panel.',
    price: 164990,
    oldPrice: 184990,
    rating: 4.7,
    reviews: 515,
    icon: Icons.laptop,
    color: Color(0xFFDC2626),
    specs: {
      'Display': '14" 2.8K OLED 120Hz',
      'CPU': 'Ryzen 9 8945HS',
      'GPU': 'RTX 4060',
      'RAM / Storage': '16GB / 1TB'
    },
    options: [Color(0xFFE5E7EB), Color(0xFF1F2937)],
  ),
  const Product(
    id: 'a1',
    name: 'WH-1000XM5 Headphones',
    brand: 'Sony',
    category: 'Audio',
    description:
        'Industry-leading noise cancellation with crystal-clear calls and up to 30 hours of battery life.',
    price: 26990,
    oldPrice: 34990,
    rating: 4.8,
    reviews: 3302,
    icon: Icons.headphones,
    color: Color(0xFFF59E0B),
    specs: {
      'Type': 'Over-ear wireless',
      'ANC': 'Yes (8 mics)',
      'Battery': '30 hours',
      'Charging': 'USB-C fast charge'
    },
    options: [Color(0xFF111827), Color(0xFFD6D3D1)],
  ),
  const Product(
    id: 'a2',
    name: 'AirPods Pro (2nd Gen)',
    brand: 'Apple',
    category: 'Audio',
    description:
        'Active Noise Cancellation, Adaptive Transparency and personalized Spatial Audio.',
    price: 22900,
    oldPrice: 26900,
    rating: 4.7,
    reviews: 5210,
    icon: Icons.earbuds,
    color: Color(0xFF8B5CF6),
    specs: {
      'Type': 'In-ear wireless',
      'Chip': 'H2',
      'Battery': '6 hrs (30 with case)',
      'Charging': 'USB-C / MagSafe'
    },
    options: [Color(0xFFF9FAFB)],
  ),
  const Product(
    id: 'w1',
    name: 'Watch Series 9',
    brand: 'Apple',
    category: 'Wearables',
    description:
        'Bright always-on display, double tap gesture and advanced health sensors.',
    price: 41900,
    oldPrice: 44900,
    rating: 4.6,
    reviews: 1478,
    icon: Icons.watch,
    color: Color(0xFFEC4899),
    specs: {
      'Size': '45mm',
      'Display': 'Always-On Retina',
      'Battery': '18 hours',
      'Water': '50m resistant'
    },
    options: [Color(0xFFEC4899), Color(0xFF1F2937), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'x1',
    name: 'MX Master 3S Mouse',
    brand: 'Logitech',
    category: 'Accessories',
    description:
        'Ergonomic wireless mouse with silent clicks and an ultra-fast scroll wheel for productivity.',
    price: 8995,
    oldPrice: 10995,
    rating: 4.8,
    reviews: 2210,
    icon: Icons.mouse,
    color: Color(0xFF14B8A6),
    specs: {
      'Sensor': '8000 DPI',
      'Connectivity': 'Bluetooth / USB receiver',
      'Battery': '70 days',
      'Buttons': '7'
    },
    options: [Color(0xFF374151), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'x2',
    name: 'Mechanical Keyboard K2',
    brand: 'Keychron',
    category: 'Accessories',
    description:
        'Wireless 75% mechanical keyboard with hot-swappable switches and RGB backlight.',
    price: 7499,
    oldPrice: 8999,
    rating: 4.5,
    reviews: 874,
    icon: Icons.keyboard,
    color: Color(0xFFF97316),
    specs: {
      'Layout': '75%',
      'Switches': 'Gateron Brown',
      'Connectivity': 'Bluetooth 5.1 / USB-C',
      'Backlight': 'RGB'
    },
    options: [Color(0xFF374151), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'x3',
    name: '65W GaN Fast Charger',
    brand: 'Anker',
    category: 'Accessories',
    description:
        'Compact 3-port GaN charger that powers your laptop, phone and tablet at the same time.',
    price: 3499,
    oldPrice: 4999,
    rating: 4.6,
    reviews: 6320,
    icon: Icons.electrical_services,
    color: Color(0xFF22C55E),
    specs: {
      'Output': '65W max',
      'Ports': '2x USB-C + 1x USB-A',
      'Tech': 'GaNPrime',
      'Safety': 'Over-heat protection'
    },
    options: [Color(0xFF111827), Color(0xFFF3F4F6)],
  ),
  const Product(
    id: 'x4',
    name: '20000mAh Power Bank',
    brand: 'Mi',
    category: 'Accessories',
    description:
        '22.5W fast-charging power bank with dual output and a slim, durable build.',
    price: 2299,
    oldPrice: 2999,
    rating: 4.4,
    reviews: 9150,
    icon: Icons.battery_charging_full,
    color: Color(0xFF3B82F6),
    specs: {
      'Capacity': '20000 mAh',
      'Output': '22.5W fast charge',
      'Ports': '2 USB-A + 1 USB-C',
      'Weight': '440g'
    },
    options: [Color(0xFF111827), Color(0xFFE5E7EB)],
  ),
];

const List<String> kCategories = [
  'All',
  'Mobiles',
  'Laptops',
  'Audio',
  'Wearables',
  'Accessories'
];

// ───────────────────────── State (no packages) ─────────────────────────

class Store extends ChangeNotifier {
  final Map<String, int> _cart = {};
  final Set<String> _wish = {};
  ThemeMode themeMode = ThemeMode.light;
  String? coupon;

  Product byId(String id) => kProducts.firstWhere((p) => p.id == id);

  // Wishlist
  bool isWished(String id) => _wish.contains(id);
  List<Product> get wishlist =>
      kProducts.where((p) => _wish.contains(p.id)).toList();
  void toggleWish(String id) {
    _wish.contains(id) ? _wish.remove(id) : _wish.add(id);
    notifyListeners();
  }

  // Cart
  Map<String, int> get cart => Map.unmodifiable(_cart);
  int get cartCount => _cart.values.fold(0, (a, b) => a + b);
  void add(String id, [int qty = 1]) {
    _cart[id] = (_cart[id] ?? 0) + qty;
    notifyListeners();
  }

  void setQty(String id, int qty) {
    if (qty <= 0) {
      _cart.remove(id);
    } else {
      _cart[id] = qty;
    }
    notifyListeners();
  }

  void remove(String id) {
    _cart.remove(id);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    coupon = null;
    notifyListeners();
  }

  // Pricing
  double get subtotal => _cart.entries
      .fold(0.0, (sum, e) => sum + byId(e.key).price * e.value);
  double get discount => coupon == 'SAVE10' ? subtotal * 0.10 : 0;
  static const double freeDeliveryAt = 50000;
  double get delivery =>
      (_cart.isEmpty || subtotal >= freeDeliveryAt) ? 0 : 99;
  double get total => subtotal - discount + delivery;

  bool applyCoupon(String code) {
    if (code.trim().toUpperCase() == 'SAVE10') {
      coupon = 'SAVE10';
      notifyListeners();
      return true;
    }
    return false;
  }

  void toggleTheme() {
    themeMode =
        themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child})
      : super(notifier: store);

  static Store of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

// ───────────────────────── App ─────────────────────────

void main() => runApp(const ShopApp());

class ShopApp extends StatefulWidget {
  const ShopApp({super.key});
  @override
  State<ShopApp> createState() => _ShopAppState();
}

class _ShopAppState extends State<ShopApp> {
  final Store store = Store();

  ThemeData _theme(Brightness b) => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF4F46E5),
        brightness: b,
        scaffoldBackgroundColor:
            b == Brightness.light ? const Color(0xFFF6F7FB) : null,
        appBarTheme: const AppBarTheme(centerTitle: false),
      );

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => MaterialApp(
          title: 'TechMart',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: store.themeMode,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

// ───────────────────────── Splash ─────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.devices_other, size: 84, color: Colors.white),
                SizedBox(height: 14),
                Text('TechMart',
                    style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1)),
                SizedBox(height: 6),
                Text('Phones • Laptops • Accessories',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Main shell (bottom nav) ─────────────────────────

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final pages = const [HomePage(), WishlistPage(), CartPage(), ProfilePage()];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Badge(
                label: Text('${store.wishlist.length}'),
                isLabelVisible: store.wishlist.isNotEmpty,
                child: const Icon(Icons.favorite_border),
              ),
              selectedIcon: const Icon(Icons.favorite),
              label: 'Wishlist'),
          NavigationDestination(
              icon: Badge(
                label: Text('${store.cartCount}'),
                isLabelVisible: store.cartCount > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: const Icon(Icons.shopping_cart),
              label: 'Cart'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}

// ───────────────────────── Home ─────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  String category = 'All';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = kProducts.where((p) {
      final inCat = category == 'All' || p.category == category;
      final q = query.toLowerCase();
      final match = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
      return inCat && match;
    }).toList();

    return CustomScrollView(
      slivers: [
        // Header + search
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hello 👋',
                              style: TextStyle(color: cs.onSurfaceVariant)),
                          const Text('Find your next gadget',
                              style: TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.notifications_none,
                          color: cs.onPrimaryContainer),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => query = v),
                  decoration: InputDecoration(
                    hintText: 'Search phones, laptops, brands…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? const Icon(Icons.tune)
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => query = ''),
                          ),
                    filled: true,
                    fillColor: cs.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Banner
        const SliverToBoxAdapter(child: BannerCarousel()),

        // Categories
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(category == 'All' ? 'Popular products' : category,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                Text('${items.length} items',
                    style: TextStyle(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),

        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  Icon(Icons.search_off, size: 64, color: cs.outline),
                  const SizedBox(height: 12),
                  const Text('No products found',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('Try a different keyword or category',
                      style: TextStyle(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.66,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) => ProductCard(product: items[i], heroPrefix: 'home'),
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Banner carousel ─────────────────────────

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});
  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  static const _banners = [
    ('Mega Mobile Fest', 'Up to 20% off on flagship phones', Icons.smartphone,
        [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
    ('Work & Play Laptops', 'No-cost EMI on select models', Icons.laptop_mac,
        [Color(0xFF0EA5E9), Color(0xFF2563EB)]),
    ('Accessories Sale', 'Use code SAVE10 at checkout', Icons.headphones,
        [Color(0xFFF97316), Color(0xFFEC4899)]),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _banners.length;
      _controller.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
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
          height: 150,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                      colors: b.$4,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.$1,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text(b.$2,
                              style: const TextStyle(color: Colors.white70)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('Shop now',
                                style: TextStyle(
                                    color: b.$4.first,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    Icon(b.$3, size: 84, color: Colors.white24),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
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
                color: _page == i
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Product card ─────────────────────────

class ProductImage extends StatelessWidget {
  final Product product;
  final double iconSize;
  const ProductImage({super.key, required this.product, this.iconSize = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            product.color.withOpacity(0.22),
            product.color.withOpacity(0.06)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
          child: Icon(product.icon, size: iconSize, color: product.color)),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final String heroPrefix;
  const ProductCard({super.key, required this.product, required this.heroPrefix});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final wished = store.isWished(product.id);

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                ProductDetailPage(product: product, heroPrefix: heroPrefix))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '$heroPrefix-${product.id}',
                    child: ProductImage(product: product),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade600,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${product.discount}% OFF',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: IconButton(
                      onPressed: () => store.toggleWish(product.id),
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (c, a) =>
                            ScaleTransition(scale: a, child: c),
                        child: Icon(
                          wished ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(wished),
                          color: wished ? Colors.red : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.brand,
                      style: TextStyle(
                          fontSize: 11, color: cs.onSurfaceVariant)),
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text('${product.rating}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                      Text(' (${product.reviews})',
                          style: TextStyle(
                              fontSize: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(money(product.price),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                            Text(money(product.oldPrice),
                                style: TextStyle(
                                    fontSize: 11,
                                    color: cs.onSurfaceVariant,
                                    decoration: TextDecoration.lineThrough)),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          store.add(product.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text('${product.name} added to cart'),
                              duration: const Duration(seconds: 2),
                            ));
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.add_shopping_cart,
                              size: 18, color: cs.onPrimary),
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
  }
}

// ───────────────────────── Product detail ─────────────────────────

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final String heroPrefix;
  const ProductDetailPage(
      {super.key, required this.product, required this.heroPrefix});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int colorIndex = 0;
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final wished = store.isWished(p.id);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: cs.surface,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: cs.surface,
              child: IconButton(
                icon: Icon(wished ? Icons.favorite : Icons.favorite_border,
                    color: wished ? Colors.red : null),
                onPressed: () => store.toggleWish(p.id),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 320,
            width: double.infinity,
            child: Hero(
              tag: '${widget.heroPrefix}-${p.id}',
              child: ProductImage(product: p, iconSize: 140),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              transform: Matrix4.translationValues(0, -24, 0),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.brand.toUpperCase(),
                                  style: TextStyle(
                                      letterSpacing: 1.2,
                                      fontSize: 12,
                                      color: cs.primary,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(p.name,
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  size: 18, color: Colors.amber),
                              const SizedBox(width: 3),
                              Text('${p.rating}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${p.reviews} reviews',
                        style: TextStyle(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(money(p.price),
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w800)),
                        const SizedBox(width: 10),
                        Text(money(p.oldPrice),
                            style: TextStyle(
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough)),
                        const SizedBox(width: 10),
                        Text('${p.discount}% off',
                            style: TextStyle(
                                color: Colors.green.shade600,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Colour',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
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
                                  color: sel ? cs.primary : Colors.transparent,
                                  width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: p.options[i],
                              child: sel
                                  ? Icon(Icons.check,
                                      size: 16,
                                      color: p.options[i].computeLuminance() >
                                              0.5
                                          ? Colors.black
                                          : Colors.white)
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    const Text('Description',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(p.description,
                        style: TextStyle(
                            height: 1.5, color: cs.onSurfaceVariant)),
                    const SizedBox(height: 20),
                    const Text('Specifications',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ...p.specs.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 120,
                              child: Text(e.key,
                                  style:
                                      TextStyle(color: cs.onSurfaceVariant)),
                            ),
                            Expanded(
                              child: Text(e.value,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _Perk(icon: Icons.local_shipping_outlined, text: 'Fast delivery'),
                        _Perk(icon: Icons.verified_outlined, text: '1-year warranty'),
                        _Perk(icon: Icons.autorenew, text: '7-day return'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              QtyStepper(
                qty: qty,
                onChanged: (v) => setState(() => qty = v < 1 ? 1 : v),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    store.add(p.id, qty);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Added $qty × ${p.name} to cart'),
                      ));
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text('Add to cart • ${money(p.price * qty)}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Perk({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: cs.primary),
          const SizedBox(height: 4),
          Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  const QtyStepper({super.key, required this.qty, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove, size: 18),
            onPressed: () => onChanged(qty - 1),
          ),
          SizedBox(
            width: 24,
            child: Text('$qty',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add, size: 18),
            onPressed: () => onChanged(qty + 1),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Wishlist ─────────────────────────

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final items = store.wishlist;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text('Wishlist',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_border, size: 72, color: cs.outline),
                      const SizedBox(height: 12),
                      const Text('Nothing saved yet',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Tap the heart on any product to save it',
                          style: TextStyle(color: cs.onSurfaceVariant)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) =>
                      ProductCard(product: items[i], heroPrefix: 'wish'),
                ),
        ),
      ],
    );
  }
}

// ───────────────────────── Cart ─────────────────────────

class CartPage extends StatefulWidget {
  const CartPage({super.key});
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

  void _checkout(Store store) async {
    final total = store.total;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(Icons.check_circle,
                  size: 88, color: Colors.green.shade500),
            ),
            const SizedBox(height: 16),
            const Text('Order placed!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Thanks for shopping with TechMart.\nTotal paid: ${money(total)}',
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Continue shopping'),
              ),
            ),
          ],
        ),
      ),
    );
    store.clearCart();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final entries = store.cart.entries.toList();

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: cs.outline),
            const SizedBox(height: 12),
            const Text('Your cart is empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Add some gadgets to get started',
                style: TextStyle(color: cs.onSurfaceVariant)),
          ],
        ),
      );
    }

    final remaining = Store.freeDeliveryAt - store.subtotal;
    final progress = (store.subtotal / Store.freeDeliveryAt).clamp(0.0, 1.0);

    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('My cart',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          ),
        ),
        // Free delivery progress
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                remaining > 0
                    ? 'Add ${money(remaining)} more for FREE delivery'
                    : '🎉 You unlocked FREE delivery',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final e = entries[i];
              final p = store.byId(e.key);
              return Dismissible(
                key: ValueKey(p.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) {
                  final qty = e.value;
                  store.remove(p.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text('${p.name} removed'),
                      action: SnackBarAction(
                          label: 'UNDO', onPressed: () => store.add(p.id, qty)),
                    ));
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: ProductImage(product: p, iconSize: 36),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(p.brand,
                                style: TextStyle(
                                    fontSize: 12, color: cs.onSurfaceVariant)),
                            const SizedBox(height: 6),
                            Text(money(p.price * e.value),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      QtyStepper(
                        qty: e.value,
                        onChanged: (v) => store.setQty(p.id, v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Summary
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _couponCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: store.coupon == null
                            ? 'Coupon code (try SAVE10)'
                            : 'SAVE10 applied ✓',
                        isDense: true,
                        prefixIcon: const Icon(Icons.local_offer_outlined),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      final ok = store.applyCoupon(_couponCtrl.text);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text(ok
                              ? 'Coupon applied: 10% off'
                              : 'Invalid coupon code'),
                        ));
                      if (ok) _couponCtrl.clear();
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SummaryRow('Subtotal', money(store.subtotal)),
              if (store.discount > 0)
                _SummaryRow('Discount (SAVE10)', '− ${money(store.discount)}',
                    color: Colors.green.shade600),
              _SummaryRow('Delivery',
                  store.delivery == 0 ? 'FREE' : money(store.delivery)),
              const Divider(height: 20),
              _SummaryRow('Total', money(store.total), bold: true),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => _checkout(store),
                  child: Text('Checkout • ${money(store.total)}'),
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
  final String label, value;
  final bool bold;
  final Color? color;
  const _SummaryRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 18 : 14,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}

// ───────────────────────── Profile ─────────────────────────

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final cs = Theme.of(context).colorScheme;

    Widget tile(IconData icon, String title, [String? sub]) => ListTile(
          leading: CircleAvatar(
            backgroundColor: cs.primaryContainer,
            child: Icon(icon, color: cs.onPrimaryContainer, size: 20),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: sub == null ? null : Text(sub),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, size: 32, color: Colors.white),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guest User',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 2),
                    Text('guest@techmart.app',
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              tile(Icons.inventory_2_outlined, 'My orders', 'Track & manage'),
              tile(Icons.location_on_outlined, 'Addresses'),
              tile(Icons.payment_outlined, 'Payment methods'),
              tile(Icons.support_agent, 'Help & support'),
              SwitchListTile(
                secondary: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  child: Icon(Icons.dark_mode_outlined,
                      color: cs.onPrimaryContainer, size: 20),
                ),
                title: const Text('Dark mode',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                value: store.themeMode == ThemeMode.dark,
                onChanged: (_) => store.toggleTheme(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
