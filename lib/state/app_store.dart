import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';

/// Shared multi-vendor marketplace state connecting Customers and multiple Business Owners.
/// When [enableFirebase] is true (production), authenticates via Firebase Auth
/// and syncs sellers, products, wishlist, orders, and requests live across devices via Firestore.
class AppStore extends ChangeNotifier {
  AppStore({this.enableFirebase = true}) {
    if (enableFirebase) {
      _backend = FirebaseBackendService();
      _startAuthListener();
      _startPublicStreams();
      _loadSavedCart();
    } else {
      _sellers.addAll(_seedSellers);
      _products.addAll(_seedProducts);
      _orders.addAll(_seedOrders);
      _requests.addAll(_seedRequests);
    }
  }

  final bool enableFirebase;
  FirebaseBackendService? _backend;
  bool get isFirebaseConnected => enableFirebase && _backend != null;

  bool authInitializing = false;
  String? lastSyncError;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<SellerProfile>>? _sellersSub;
  StreamSubscription<List<Product>>? _productsSub;
  StreamSubscription<List<OrderRecord>>? _ordersSub;
  StreamSubscription<List<CustomerRequest>>? _requestsSub;
  StreamSubscription<Set<String>>? _wishSub;

  // Demo credentials only used when enableFirebase == false (unit/widget tests).
  static const String demoCustomerEmail = 'customer@themobilechapter.com';
  static const String demoCustomerPassword = 'user123';
  static const String demoAdminEmail = 'admin@themobilechapter.com';
  static const String demoAdminPassword = 'admin123';

  final List<UserAccount> _registeredCustomers = [
    const UserAccount(
      id: 'u1',
      name: 'Aarav Sharma',
      email: demoCustomerEmail,
      phone: '+91 98765 43210',
      role: UserRole.customer,
    ),
  ];

  final Map<String, String> _passwords = {
    demoCustomerEmail: demoCustomerPassword,
    demoAdminEmail: demoAdminPassword,
  };

  UserAccount? _currentUser;
  UserAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isSeller => _currentUser?.role == UserRole.seller;
  bool get isBusiness => _currentUser?.isBusiness ?? false;

  int customerTabIndex = 0;

  void setCustomerTab(int index) {
    customerTabIndex = index;
    notifyListeners();
  }

  // ── Sellers / Business Owner Profiles ──────────────────────────────────

  final List<SellerProfile> _sellers = [];
  List<SellerProfile> get sellers => List.unmodifiable(_sellers);

  SellerProfile? sellerById(String id) {
    for (final s in _sellers) {
      if (s.id == id) return s;
    }
    return null;
  }

  SellerProfile? get currentSellerProfile {
    final user = _currentUser;
    if (user == null || !user.isBusiness) return null;
    final found = sellerById(user.storeId ?? user.id);
    if (found != null) return found;
    return SellerProfile(
      id: user.id,
      ownerName: user.name,
      storeName: user.businessTitle ?? '${user.name} Store',
      bio: 'Verified seller on The Mobile Chapter marketplace.',
      city: 'India',
      phone: user.phone,
      rating: 4.9,
      isVerified: true,
      createdAt: DateTime.now(),
    );
  }

  List<Product> productsForSeller(String sellerId) =>
      _products.where((p) => p.sellerId == sellerId).toList();

  /// Products visible inside the logged-in Business Owner's management portal.
  /// Platform admins see all listings; individual sellers see only their own!
  List<Product> get managedProducts {
    final user = _currentUser;
    if (user == null) return [];
    if (user.role == UserRole.admin) return List.unmodifiable(_products);
    final sid = user.storeId ?? user.id;
    return _products.where((p) => p.sellerId == sid).toList();
  }

  /// Orders visible inside the logged-in Business Owner's dashboard.
  List<OrderRecord> get managedOrders {
    final user = _currentUser;
    if (user == null) return [];
    if (user.role == UserRole.admin) return List.unmodifiable(_orders);
    final sid = user.storeId ?? user.id;
    return _orders.where((o) => o.resolvedSellerIds.contains(sid)).toList();
  }

  double get managedRevenue {
    final user = _currentUser;
    if (user == null) return 0;
    if (user.role == UserRole.admin) return totalRevenue;
    final sid = user.storeId ?? user.id;
    return managedOrders
        .where((o) => o.status != OrderStatus.cancelled)
        .fold(0.0, (sum, o) => sum + o.totalForSeller(sid));
  }

  Future<void> saveSellerProfile(SellerProfile updated) async {
    if (isFirebaseConnected) {
      if (sellerById(updated.id) == null) {
        await _backend!.createSellerProfile(updated);
      } else {
        await _backend!.updateSellerProfile(updated);
      }
      // Also update denormalized sellerName/sellerCity on this seller's own products.
      for (final p in productsForSeller(updated.id)) {
        if (p.sellerName != updated.storeName || p.sellerCity != updated.city) {
          await _backend!.updateProduct(
            p.copyWith(sellerName: updated.storeName, sellerCity: updated.city),
          );
        }
      }
    } else {
      final idx = _sellers.indexWhere((s) => s.id == updated.id);
      if (idx == -1) {
        _sellers.insert(0, updated);
      } else {
        _sellers[idx] = updated;
      }
      for (var i = 0; i < _products.length; i++) {
        if (_products[i].sellerId == updated.id) {
          _products[i] = _products[i].copyWith(
            sellerName: updated.storeName,
            sellerCity: updated.city,
          );
        }
      }
      notifyListeners();
    }
  }

  // ── Firebase Real-Time Subscriptions ────────────────────────────────────

  void _startAuthListener() {
    final backend = _backend!;
    authInitializing = true;
    _authSub = backend.auth.authStateChanges().listen((fbUser) async {
      if (fbUser == null) {
        _cancelUserStreams();
        _currentUser = null;
        _orders.clear();
        _requests.clear();
        _wish.clear();
        authInitializing = false;
        notifyListeners();
        return;
      }

      if (_currentUser?.id == fbUser.uid) {
        authInitializing = false;
        notifyListeners();
        return;
      }

      try {
        final profile = await backend.fetchUserProfile(fbUser.uid);
        if (profile != null) {
          _currentUser = profile;
          _startUserStreams(profile);
        }
      } catch (e) {
        lastSyncError = e.toString();
      } finally {
        authInitializing = false;
        notifyListeners();
      }
    });
  }

  void _startPublicStreams() {
    _sellersSub?.cancel();
    _sellersSub = _backend!.streamSellers().listen(
      (items) {
        _sellers
          ..clear()
          ..addAll(items);
        notifyListeners();
      },
      onError: (e) {
        lastSyncError = 'Sellers sync error: $e';
        notifyListeners();
      },
    );

    _productsSub?.cancel();
    _productsSub = _backend!.streamProducts().listen(
      (items) {
        _products
          ..clear()
          ..addAll(items);
        lastSyncError = null;
        notifyListeners();
      },
      onError: (e) {
        lastSyncError = 'Catalog sync error: $e';
        notifyListeners();
      },
    );
  }

  void _startUserStreams(UserAccount user) {
    _cancelUserStreams();
    final backend = _backend!;

    if (user.role == UserRole.admin) {
      _ordersSub = backend.streamAllOrders().listen((list) {
        _orders
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
      _requestsSub = backend.streamAllRequests().listen((list) {
        _requests
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
    } else if (user.role == UserRole.seller) {
      _ordersSub = backend.streamSellerOrders(user.storeId ?? user.id).listen(
        (list) {
          _orders
            ..clear()
            ..addAll(list);
          notifyListeners();
        },
        onError: (e) {
          lastSyncError = 'Seller orders sync error: $e';
          notifyListeners();
        },
      );
      _requestsSub = backend.streamAllRequests().listen((list) {
        _requests
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
    } else {
      _ordersSub = backend.streamUserOrders(user.id).listen((list) {
        _orders
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
      _requestsSub = backend.streamUserRequests(user.id).listen((list) {
        _requests
          ..clear()
          ..addAll(list);
        notifyListeners();
      });
      _wishSub = backend.streamWishlist(user.id).listen((ids) {
        _wish
          ..clear()
          ..addAll(ids);
        notifyListeners();
      });
    }
  }

  void _cancelUserStreams() {
    _ordersSub?.cancel();
    _requestsSub?.cancel();
    _wishSub?.cancel();
    _ordersSub = null;
    _requestsSub = null;
    _wishSub = null;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _sellersSub?.cancel();
    _productsSub?.cancel();
    _cancelUserStreams();
    super.dispose();
  }

  // ── Authentication ──────────────────────────────────────────────────────

  String _friendlyAuthError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Invalid email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Use a stronger password (at least 6 characters).';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection.';
        case 'operation-not-allowed':
          return 'Email/Password sign-in is not enabled yet in Firebase Console.';
        default:
          return e.message ?? 'Authentication failed (${e.code}).';
      }
    }
    return e.toString();
  }

  Future<String?> loginCustomer(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return 'Enter your email and password.';
    }

    if (!isFirebaseConnected) {
      final expected = _passwords[normalized];
      if (expected == null || expected != password) {
        return 'Invalid customer credentials.';
      }
      _currentUser = _registeredCustomers.firstWhere(
        (u) => u.email.toLowerCase() == normalized,
      );
      notifyListeners();
      return null;
    }

    try {
      final backend = _backend!;
      final cred = await backend.auth.signInWithEmailAndPassword(
        email: normalized,
        password: password,
      );
      final uid = cred.user!.uid;
      var profile = await backend.fetchUserProfile(uid);
      if (profile == null) {
        await backend.createCustomerProfile(
          uid: uid,
          name: cred.user?.displayName ?? normalized.split('@').first,
          email: normalized,
          phone: '+91 00000 00000',
        );
        profile = await backend.fetchUserProfile(uid);
      }
      _currentUser = profile;
      if (profile != null) _startUserStreams(profile);
      notifyListeners();
      return null;
    } catch (e) {
      return _friendlyAuthError(e);
    }
  }

  Future<String?> registerCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (name.trim().isEmpty || normalized.isEmpty || phone.trim().length < 10) {
      return 'Please complete all fields with a valid phone number.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    if (!isFirebaseConnected) {
      if (_passwords.containsKey(normalized)) {
        return 'An account with this email already exists.';
      }
      final user = UserAccount(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        email: normalized,
        phone: phone.trim(),
        role: UserRole.customer,
      );
      _registeredCustomers.add(user);
      _passwords[normalized] = password;
      _currentUser = user;
      notifyListeners();
      return null;
    }

    try {
      final backend = _backend!;
      final cred = await backend.auth.createUserWithEmailAndPassword(
        email: normalized,
        password: password,
      );
      final uid = cred.user!.uid;
      await backend.createCustomerProfile(
        uid: uid,
        name: name.trim(),
        email: normalized,
        phone: phone.trim(),
      );
      final profile = await backend.fetchUserProfile(uid);
      _currentUser = profile;
      if (profile != null) _startUserStreams(profile);
      notifyListeners();
      return null;
    } catch (e) {
      return _friendlyAuthError(e);
    }
  }

  /// Creates a new Business Owner (Seller) profile with its own public storefront.
  Future<String?> registerBusinessOwner({
    required String ownerName,
    required String storeName,
    required String city,
    required String phone,
    required String bio,
    required String email,
    required String password,
    String? gstNumber,
    int accentColorHex = 0xFF2F7BFF,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (ownerName.trim().isEmpty ||
        storeName.trim().length < 2 ||
        city.trim().isEmpty ||
        phone.trim().length < 10) {
      return 'Complete owner name, store name, city, and valid phone number.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    if (!isFirebaseConnected) {
      if (_passwords.containsKey(normalized)) {
        return 'An account with this email already exists.';
      }
      final uid = 'seller_${DateTime.now().millisecondsSinceEpoch}';
      final seller = SellerProfile(
        id: uid,
        ownerName: ownerName.trim(),
        storeName: storeName.trim(),
        bio: bio.trim().isEmpty
            ? 'Quality-checked devices & accessories in ${city.trim()}.'
            : bio.trim(),
        city: city.trim(),
        phone: phone.trim(),
        gstNumber: (gstNumber ?? '').trim().isEmpty ? null : gstNumber!.trim(),
        rating: 5.0,
        isVerified: true,
        accentColorHex: accentColorHex,
        createdAt: DateTime.now(),
      );
      final user = UserAccount(
        id: uid,
        name: ownerName.trim(),
        email: normalized,
        phone: phone.trim(),
        role: UserRole.seller,
        businessTitle: seller.storeName,
        storeId: uid,
      );
      _sellers.insert(0, seller);
      _registeredCustomers.add(user);
      _passwords[normalized] = password;
      _currentUser = user;
      notifyListeners();
      return null;
    }

    try {
      final backend = _backend!;
      final cred = await backend.auth.createUserWithEmailAndPassword(
        email: normalized,
        password: password,
      );
      final uid = cred.user!.uid;
      final seller = SellerProfile(
        id: uid,
        ownerName: ownerName.trim(),
        storeName: storeName.trim(),
        bio: bio.trim().isEmpty
            ? 'Quality-checked devices & accessories in ${city.trim()}.'
            : bio.trim(),
        city: city.trim(),
        phone: phone.trim(),
        gstNumber: (gstNumber ?? '').trim().isEmpty ? null : gstNumber!.trim(),
        rating: 5.0,
        isVerified: true,
        accentColorHex: accentColorHex,
        createdAt: DateTime.now(),
      );
      await backend.createSellerAccount(
        uid: uid,
        ownerName: ownerName,
        email: normalized,
        phone: phone,
        seller: seller,
      );
      final profile = await backend.fetchUserProfile(uid);
      _currentUser = profile;
      if (profile != null) _startUserStreams(profile);
      notifyListeners();
      return null;
    } catch (e) {
      return _friendlyAuthError(e);
    }
  }

  Future<String?> loginBusiness(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return 'Enter your business email and password.';
    }

    if (!isFirebaseConnected) {
      if (normalized == demoAdminEmail && password == demoAdminPassword) {
        _currentUser = const UserAccount(
          id: 'seller_tmc',
          name: 'The Mobile Chapter Owner',
          email: demoAdminEmail,
          phone: '+91 80079 31662',
          role: UserRole.admin,
          businessTitle: 'The Mobile Chapter Official',
          storeId: 'seller_tmc',
        );
        notifyListeners();
        return null;
      }
      final expected = _passwords[normalized];
      if (expected == null || expected != password) {
        return 'Invalid business credentials.';
      }
      final found = _registeredCustomers.where(
        (u) => u.email.toLowerCase() == normalized && u.isBusiness,
      );
      if (found.isEmpty) {
        return 'This email is registered as a customer account.';
      }
      _currentUser = found.first;
      notifyListeners();
      return null;
    }

    try {
      final backend = _backend!;
      final cred = await backend.auth.signInWithEmailAndPassword(
        email: normalized,
        password: password,
      );
      final uid = cred.user!.uid;
      final profile = await backend.fetchUserProfile(uid);
      if (profile == null || !profile.isBusiness) {
        await backend.auth.signOut();
        return 'This account is a Customer account. Use Create Business Profile to sell products.';
      }
      _currentUser = profile;
      _startUserStreams(profile);
      if (profile.role == UserRole.admin) {
        unawaited(backend.seedSellersIfEmpty(_seedSellers));
        unawaited(backend.seedProductsIfEmpty(_seedProducts));
      }
      notifyListeners();
      return null;
    } catch (e) {
      return _friendlyAuthError(e);
    }
  }

  Future<void> seedDemoMarketplaceNow() async {
    if (!isFirebaseConnected) return;
    await _backend!.seedSellersIfEmpty(_seedSellers);
    await _backend!.seedProductsIfEmpty(_seedProducts);
  }

  void switchToDemoRole(UserRole role) {
    if (isFirebaseConnected) return;
    if (role == UserRole.admin || role == UserRole.seller) {
      loginBusiness(demoAdminEmail, demoAdminPassword);
    } else {
      loginCustomer(demoCustomerEmail, demoCustomerPassword);
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      return 'Enter a valid email address.';
    }

    if (!isFirebaseConnected) {
      return null;
    }

    try {
      await _backend!.auth.sendPasswordResetEmail(email: normalized);
      return null;
    } catch (e) {
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'invalid-email':
            return 'Enter a valid email address.';
          case 'user-not-found':
            return 'No account found with this email address.';
          case 'too-many-requests':
            return 'Too many attempts. Please wait a minute and try again.';
          default:
            return _friendlyAuthError(e);
        }
      }
      return e.toString();
    }
  }

  Future<void> logout() async {
    _cancelUserStreams();
    _currentUser = null;
    customerTabIndex = 0;
    _cart.clear();
    coupon = null;
    if (isFirebaseConnected) {
      await _backend!.auth.signOut();
    }
    notifyListeners();
  }

  // ── Products (managed by Business Owners, purchased by Customers) ───────

  final List<Product> _products = [];
  List<Product> get products => List.unmodifiable(_products);

  Product? byIdOrNull(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Product byId(String id) => _products.firstWhere((p) => p.id == id);

  Future<void> addProduct(Product product) async {
    final seller = currentSellerProfile;
    final enriched = seller == null
        ? product
        : product.copyWith(
            sellerId: seller.id,
            sellerName: seller.storeName,
            sellerCity: seller.city,
          );
    if (isFirebaseConnected) {
      await _backend!.createProduct(enriched);
    } else {
      _products.insert(0, enriched);
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product updated) async {
    if (isFirebaseConnected) {
      await _backend!.updateProduct(updated);
    } else {
      final idx = _products.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        _products[idx] = updated;
        notifyListeners();
      }
    }
  }

  Future<void> deleteProduct(String id) async {
    _cart.remove(id);
    _wish.remove(id);
    if (isFirebaseConnected) {
      await _backend!.deleteProduct(id);
    } else {
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    }
  }

  int get lowStockCount =>
      managedProducts.where((p) => p.stock > 0 && p.stock <= 2).length;
  int get outOfStockCount =>
      managedProducts.where((p) => p.stock == 0).length;

  // ── Wishlist ────────────────────────────────────────────────────────────

  final Set<String> _wish = {};
  bool isWished(String id) => _wish.contains(id);
  List<Product> get wishlist =>
      _products.where((p) => _wish.contains(p.id)).toList();

  Future<void> toggleWish(String id) async {
    if (_wish.contains(id)) {
      _wish.remove(id);
    } else {
      _wish.add(id);
    }
    notifyListeners();
    if (isFirebaseConnected &&
        _currentUser != null &&
        _currentUser!.role == UserRole.customer) {
      try {
        await _backend!.saveWishlist(_currentUser!.id, _wish);
      } catch (e) {
        lastSyncError = 'Could not sync wishlist: $e';
      }
    }
  }

  // ── Cart & Pricing ──────────────────────────────────────────────────────

  final Map<String, int> _cart = {};
  String? coupon;
  static const String _cartPrefsKey = 'tmc_saved_cart_v1';
  static const String _couponPrefsKey = 'tmc_saved_coupon_v1';

  Future<void> _loadSavedCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cartPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _cart.clear();
          decoded.forEach((k, v) {
            final qty = (v as num?)?.toInt() ?? 0;
            if (qty > 0) _cart[k.toString()] = qty;
          });
        }
      }
      coupon = prefs.getString(_couponPrefsKey);
      notifyListeners();
    } catch (_) {
      // Ignore storage errors on restricted environments.
    }
  }

  void _persistCart() {
    if (!enableFirebase) return;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString(_cartPrefsKey, jsonEncode(_cart));
      if (coupon != null) {
        prefs.setString(_couponPrefsKey, coupon!);
      } else {
        prefs.remove(_couponPrefsKey);
      }
    }).catchError((_) {});
  }

  Map<String, int> get cart => Map.unmodifiable(_cart);
  int get cartCount => _cart.values.fold(0, (a, b) => a + b);

  static const double freeDeliveryAt = 10000;

  void addToCart(String id, [int qty = 1]) {
    final p = byIdOrNull(id);
    if (p == null || p.stock <= 0) return;
    final nextQty = ((_cart[id] ?? 0) + qty).clamp(1, p.stock);
    _cart[id] = nextQty;
    _persistCart();
    notifyListeners();
  }

  void setQty(String id, int qty) {
    if (qty <= 0) {
      _cart.remove(id);
    } else {
      final p = byIdOrNull(id);
      if (p == null) return;
      _cart[id] = qty.clamp(1, p.stock);
    }
    _persistCart();
    notifyListeners();
  }

  void removeFromCart(String id) {
    _cart.remove(id);
    _persistCart();
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    coupon = null;
    _persistCart();
    notifyListeners();
  }

  double get subtotal => _cart.entries.fold(0.0, (sum, e) {
        final p = byIdOrNull(e.key);
        return sum + (p == null ? 0 : p.price * e.value);
      });

  double get discount {
    if (coupon == 'CHAPTER10' || coupon == 'SAVE10') {
      return subtotal * 0.10;
    }
    return 0;
  }

  double get delivery =>
      (_cart.isEmpty || subtotal >= freeDeliveryAt) ? 0 : 99;

  double get total => (subtotal - discount + delivery).clamp(0, double.infinity);

  bool applyCoupon(String code) {
    final clean = code.trim().toUpperCase();
    if (clean == 'CHAPTER10' || clean == 'SAVE10') {
      coupon = clean;
      _persistCart();
      notifyListeners();
      return true;
    }
    return false;
  }

  void removeCoupon() {
    coupon = null;
    _persistCart();
    notifyListeners();
  }

  // ── Orders & Payment Gateway Flow ──────────────────────────────────────

  final List<OrderRecord> _orders = [];
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  List<OrderRecord> get myOrders {
    final user = _currentUser;
    if (user == null) return [];
    if (isFirebaseConnected) return List.unmodifiable(_orders);
    return _orders
        .where((o) => o.customerEmail.toLowerCase() == user.email.toLowerCase())
        .toList();
  }

  double get totalRevenue => _orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0.0, (sum, o) => sum + o.total);

  Future<OrderRecord> placeOrder({
    required String customerName,
    required String customerPhone,
    required String address,
    required PaymentMethod paymentMethod,
    int? emiMonths,
  }) async {
    final rand = Random();
    final orderId = 'TMC-${1045 + _orders.length}-${100 + rand.nextInt(899)}';
    final txnId = paymentMethod == PaymentMethod.cod
        ? 'COD-$orderId'
        : 'TMC_PAY_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}${rand.nextInt(99)}';

    final lineItems = <OrderLineItem>[];
    for (final entry in _cart.entries) {
      final p = byIdOrNull(entry.key);
      if (p == null) continue;
      lineItems.add(OrderLineItem(
        productId: p.id,
        productName: p.name,
        brand: p.brand,
        condition: p.condition,
        unitPrice: p.price,
        qty: entry.value,
        sellerId: p.sellerId,
        sellerName: p.sellerName,
      ));
    }
    final uniqueSellerIds = lineItems.map((i) => i.sellerId).toSet().toList();

    final record = OrderRecord(
      id: orderId,
      customerId: _currentUser?.id ?? 'u1',
      customerName: customerName.trim(),
      customerEmail: _currentUser?.email ?? demoCustomerEmail,
      customerPhone: customerPhone.trim(),
      address: address.trim(),
      items: lineItems,
      sellerIds: uniqueSellerIds,
      subtotal: subtotal,
      discount: discount,
      delivery: delivery,
      total: total,
      paymentMethod: paymentMethod,
      paymentStatus:
          paymentMethod == PaymentMethod.cod ? 'Pay on Delivery' : 'Paid',
      transactionId: txnId,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      emiMonths: emiMonths,
    );

    if (isFirebaseConnected) {
      await _backend!.createOrderAndDecrementStock(record);
    } else {
      for (final item in lineItems) {
        final idx = _products.indexWhere((p) => p.id == item.productId);
        if (idx != -1) {
          final p = _products[idx];
          _products[idx] = p.copyWith(stock: (p.stock - item.qty).clamp(0, 999));
        }
      }
      _orders.insert(0, record);
    }

    _cart.clear();
    coupon = null;
    _persistCart();
    notifyListeners();
    return record;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    if (isFirebaseConnected) {
      await _backend!.updateOrderStatus(orderId, status);
    } else {
      final idx = _orders.indexWhere((o) => o.id == orderId);
      if (idx != -1) {
        _orders[idx] = _orders[idx].copyWith(status: status);
        notifyListeners();
      }
    }
  }

  // ── Repair & Custom Sourcing Requests ───────────────────────────────────

  final List<CustomerRequest> _requests = [];
  List<CustomerRequest> get requests => List.unmodifiable(_requests);

  List<CustomerRequest> get myRequests {
    final user = _currentUser;
    if (user == null) return [];
    if (isFirebaseConnected) return List.unmodifiable(_requests);
    return _requests
        .where((r) => r.customerPhone == user.phone || r.customerName == user.name)
        .toList();
  }

  Future<void> addRequest(CustomerRequest request) async {
    final enriched = CustomerRequest(
      id: request.id,
      customerId: _currentUser?.id ?? 'u1',
      type: request.type,
      customerName: request.customerName,
      customerPhone: request.customerPhone,
      city: request.city,
      deviceModel: request.deviceModel,
      details: request.details,
      budget: request.budget,
      status: request.status,
      createdAt: request.createdAt,
    );
    if (isFirebaseConnected) {
      await _backend!.createRequest(enriched);
    } else {
      _requests.insert(0, enriched);
      notifyListeners();
    }
  }

  Future<void> updateRequestStatus(String id, RequestStatus status) async {
    if (isFirebaseConnected) {
      await _backend!.updateRequestStatus(id, status);
    } else {
      final idx = _requests.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _requests[idx] = _requests[idx].copyWith(status: status);
        notifyListeners();
      }
    }
  }
}

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

// ── Seed Multi-Vendor Sellers & Catalog ──────────────────────────────────

final List<SellerProfile> _seedSellers = [
  SellerProfile(
    id: 'seller_tmc',
    ownerName: 'The Mobile Chapter Team',
    storeName: 'The Mobile Chapter Official',
    bio: 'Flagship store for 4-point inspected pre-owned iPhones, MacBooks & fast doorstep repairs.',
    city: 'Pune',
    phone: '+91 80079 31662',
    gstNumber: '27AABCT1234F1Z5',
    rating: 4.9,
    isVerified: true,
    accentColorHex: 0xFF2F7BFF,
    createdAt: DateTime.now().subtract(const Duration(days: 60)),
  ),
  SellerProfile(
    id: 'seller_apex',
    ownerName: 'Rohan Mehta',
    storeName: 'Apex Tech & Gadgets',
    bio: 'Certified Android flagships and creator laptops with transparent battery health reports.',
    city: 'Mumbai',
    phone: '+91 98201 44556',
    gstNumber: '27AADCA5678G1Z9',
    rating: 4.8,
    isVerified: true,
    accentColorHex: 0xFF3CF0B5,
    createdAt: DateTime.now().subtract(const Duration(days: 40)),
  ),
  SellerProfile(
    id: 'seller_pulse',
    ownerName: 'Priya Nair',
    storeName: 'Pulse Audio & Wearables',
    bio: '100% sealed-box smartwatches, earbuds, GaN chargers and premium cases with GST bill.',
    city: 'Bengaluru',
    phone: '+91 99001 77889',
    gstNumber: '29AABCP9988H1Z1',
    rating: 4.7,
    isVerified: true,
    accentColorHex: 0xFFF97316,
    createdAt: DateTime.now().subtract(const Duration(days: 25)),
  ),
];

final List<Product> _seedProducts = [
  const Product(
    id: 'm1',
    sellerId: 'seller_tmc',
    sellerName: 'The Mobile Chapter Official',
    sellerCity: 'Pune',
    name: 'iPhone 15 Pro (256GB)',
    brand: 'Apple',
    category: 'Mobiles',
    condition: ProductCondition.preOwned,
    grade: 'A+',
    batteryHealth: 94,
    warrantyMonths: 6,
    stock: 3,
    isFeatured: true,
    description:
        'Quality-checked titanium flagship with A17 Pro chip. Spotless screen, original display, verified True Tone and Face ID.',
    price: 78999,
    oldPrice: 134900,
    rating: 4.9,
    reviews: 124,
    icon: Icons.phone_iphone,
    color: Color(0xFF5CC8FF),
    specs: {
      'Condition': 'Pre-owned · Grade A+',
      'Battery Health': '94%',
      'Display': '6.1" Super Retina XDR',
      'Storage': '256GB',
    },
    options: [Color(0xFF9CA3AF), Color(0xFF1E3A8A), Color(0xFFF5F5F4)],
  ),
  const Product(
    id: 'm2',
    sellerId: 'seller_apex',
    sellerName: 'Apex Tech & Gadgets',
    sellerCity: 'Mumbai',
    name: 'Galaxy S24 Ultra (256GB)',
    brand: 'Samsung',
    category: 'Mobiles',
    condition: ProductCondition.preOwned,
    grade: 'A+',
    batteryHealth: 96,
    warrantyMonths: 6,
    stock: 2,
    isFeatured: true,
    description:
        'Flagship Android with 200MP camera, S Pen and 6.8" Dynamic AMOLED. Zero screen burn, full 4-point inspection passed.',
    price: 76500,
    oldPrice: 129999,
    rating: 4.8,
    reviews: 89,
    icon: Icons.smartphone,
    color: Color(0xFF2F7BFF),
    specs: {
      'Condition': 'Pre-owned · Grade A+',
      'Battery Health': '96%',
      'Display': '6.8" QHD+ AMOLED',
      'RAM / Storage': '12GB / 256GB',
    },
    options: [Color(0xFF1F2937), Color(0xFFA78BFA), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'm3',
    sellerId: 'seller_tmc',
    sellerName: 'The Mobile Chapter Official',
    sellerCity: 'Pune',
    name: 'iPhone 13 (128GB)',
    brand: 'Apple',
    category: 'Mobiles',
    condition: ProductCondition.preOwned,
    grade: 'A',
    batteryHealth: 89,
    warrantyMonths: 6,
    stock: 5,
    description:
        'Best-selling pre-owned iPhone with clean frame, crisp cameras and strong daily battery life. Includes charging cable.',
    price: 34999,
    oldPrice: 59900,
    rating: 4.7,
    reviews: 214,
    icon: Icons.phone_iphone,
    color: Color(0xFF3CF0B5),
    specs: {
      'Condition': 'Pre-owned · Grade A',
      'Battery Health': '89%',
      'Display': '6.1" Super Retina XDR',
      'Storage': '128GB',
    },
    options: [Color(0xFF111827), Color(0xFF2563EB), Color(0xFFF3F4F6)],
  ),
  const Product(
    id: 'm4',
    sellerId: 'seller_apex',
    sellerName: 'Apex Tech & Gadgets',
    sellerCity: 'Mumbai',
    name: 'Pixel 8 (128GB)',
    brand: 'Google',
    category: 'Mobiles',
    condition: ProductCondition.refurbished,
    grade: 'A',
    batteryHealth: 92,
    warrantyMonths: 6,
    stock: 4,
    description:
        'Refurbished Pixel 8 with clean Android, AI camera suite and 120Hz OLED display. Tested network, speakers and sensors.',
    price: 39999,
    oldPrice: 75999,
    rating: 4.6,
    reviews: 67,
    icon: Icons.smartphone,
    color: Color(0xFF10B981),
    specs: {
      'Condition': 'Refurbished · Grade A',
      'Battery Health': '92%',
      'Chip': 'Tensor G3',
      'RAM / Storage': '8GB / 128GB',
    },
    options: [Color(0xFF111827), Color(0xFF6EE7B7)],
  ),
  const Product(
    id: 'm5',
    sellerId: 'seller_tmc',
    sellerName: 'The Mobile Chapter Official',
    sellerCity: 'Pune',
    name: 'iPhone 16 (128GB)',
    brand: 'Apple',
    category: 'Mobiles',
    condition: ProductCondition.brandNew,
    grade: 'Sealed',
    warrantyMonths: 12,
    stock: 3,
    description:
        'Brand-new sealed unit with full 1-year official Apple India warranty and GST invoice.',
    price: 71999,
    oldPrice: 79900,
    rating: 4.9,
    reviews: 158,
    icon: Icons.phone_iphone,
    color: Color(0xFF818CF8),
    specs: {
      'Condition': 'Brand New Sealed',
      'Chip': 'A18',
      'Display': '6.1" OLED',
      'Warranty': '12 months Apple',
    },
    options: [Color(0xFF111827), Color(0xFF3B82F6), Color(0xFFF3F4F6)],
  ),
  const Product(
    id: 'l1',
    sellerId: 'seller_tmc',
    sellerName: 'The Mobile Chapter Official',
    sellerCity: 'Pune',
    name: 'MacBook Air M3 (256GB)',
    brand: 'Apple',
    category: 'Laptops',
    condition: ProductCondition.preOwned,
    grade: 'A+',
    batteryHealth: 97,
    warrantyMonths: 6,
    stock: 2,
    isFeatured: true,
    description:
        'Ultra-thin fanless laptop with only 32 charge cycles. Verified keyboard, trackpad, ports and MagSafe adapter included.',
    price: 82999,
    oldPrice: 114900,
    rating: 4.9,
    reviews: 54,
    icon: Icons.laptop_mac,
    color: Color(0xFF64748B),
    specs: {
      'Condition': 'Pre-owned · Grade A+',
      'Battery Health': '97% (32 cycles)',
      'Chip': 'Apple M3',
      'RAM / Storage': '8GB / 256GB',
    },
    options: [Color(0xFF1F2937), Color(0xFF9CA3AF)],
  ),
  const Product(
    id: 'l2',
    sellerId: 'seller_apex',
    sellerName: 'Apex Tech & Gadgets',
    sellerCity: 'Mumbai',
    name: 'Dell XPS 14 OLED',
    brand: 'Dell',
    category: 'Laptops',
    condition: ProductCondition.preOwned,
    grade: 'A',
    batteryHealth: 91,
    warrantyMonths: 6,
    stock: 1,
    description:
        'Creator powerhouse with crisp 3.2K OLED panel, Intel Core Ultra 7 and 16GB RAM. Ideal for work and study.',
    price: 94990,
    oldPrice: 169990,
    rating: 4.7,
    reviews: 31,
    icon: Icons.laptop_chromebook,
    color: Color(0xFF0EA5E9),
    specs: {
      'Condition': 'Pre-owned · Grade A',
      'Battery Health': '91%',
      'CPU': 'Intel Core Ultra 7',
      'RAM / Storage': '16GB / 512GB',
    },
    options: [Color(0xFFD1D5DB), Color(0xFF374151)],
  ),
  const Product(
    id: 'w1',
    sellerId: 'seller_pulse',
    sellerName: 'Pulse Audio & Wearables',
    sellerCity: 'Bengaluru',
    name: 'CMF Watch Pro 2',
    brand: 'CMF by Nothing',
    category: 'Wearables',
    condition: ProductCondition.brandNew,
    grade: 'Sealed',
    warrantyMonths: 12,
    stock: 6,
    isFeatured: true,
    description:
        'Featured from our store showcase: AMOLED display, Bluetooth calling, built-in GPS and interchangeable bezel design.',
    price: 4499,
    oldPrice: 5499,
    rating: 4.6,
    reviews: 92,
    icon: Icons.watch,
    color: Color(0xFFF97316),
    specs: {
      'Condition': 'Brand New Sealed',
      'Display': '1.32" AMOLED',
      'Battery': 'Up to 11 days',
      'Features': 'BT Calling · GPS',
    },
    options: [Color(0xFF1F2937), Color(0xFFF97316), Color(0xFFD1D5DB)],
  ),
  const Product(
    id: 'a1',
    sellerId: 'seller_pulse',
    sellerName: 'Pulse Audio & Wearables',
    sellerCity: 'Bengaluru',
    name: 'boAt Airdopes Pulse',
    brand: 'boAt',
    category: 'Audio',
    condition: ProductCondition.brandNew,
    grade: 'Sealed',
    warrantyMonths: 12,
    stock: 12,
    description:
        'Popular store pick from our Instagram showcase: deep bass, ENx clear calling and ASAP fast charge.',
    price: 1299,
    oldPrice: 2990,
    rating: 4.5,
    reviews: 178,
    icon: Icons.earbuds,
    color: Color(0xFF3CF0B5),
    specs: {
      'Condition': 'Brand New Sealed',
      'Playback': 'Up to 40 hrs',
      'Calling': 'ENx Tech',
      'Charging': 'USB-C Fast Charge',
    },
    options: [Color(0xFF111827), Color(0xFF0EA5E9), Color(0xFFE5E7EB)],
  ),
  const Product(
    id: 'x1',
    sellerId: 'seller_pulse',
    sellerName: 'Pulse Audio & Wearables',
    sellerCity: 'Bengaluru',
    name: '65W GaN Fast Charger',
    brand: 'Anker',
    category: 'Accessories',
    condition: ProductCondition.brandNew,
    grade: 'Sealed',
    warrantyMonths: 18,
    stock: 15,
    description:
        'Compact 3-port GaN charger to power your phone, earbuds and laptop safely together.',
    price: 2999,
    oldPrice: 4999,
    rating: 4.7,
    reviews: 204,
    icon: Icons.electrical_services,
    color: Color(0xFF22C55E),
    specs: {
      'Output': '65W max',
      'Ports': '2× USB-C + 1× USB-A',
      'Safety': 'ActiveShield temp guard',
    },
    options: [Color(0xFF111827), Color(0xFFF3F4F6)],
  ),
  const Product(
    id: 'x2',
    sellerId: 'seller_tmc',
    sellerName: 'The Mobile Chapter Official',
    sellerCity: 'Pune',
    name: 'MagSafe Case + Tempered Glass',
    brand: 'The Mobile Chapter',
    category: 'Accessories',
    condition: ProductCondition.brandNew,
    grade: 'New',
    warrantyMonths: 3,
    stock: 20,
    description:
        'Essential combo pack — matte shockproof MagSafe cover paired with edge-to-edge 9H tempered glass.',
    price: 799,
    oldPrice: 1499,
    rating: 4.6,
    reviews: 88,
    icon: Icons.phonelink_setup,
    color: Color(0xFF38BDF8),
    specs: {
      'Compatibility': 'iPhone 13 / 14 / 15 / 16',
      'Protection': 'Shockproof + 9H Glass',
      'Bundle': 'Cover + Screen Guard',
    },
    options: [Color(0xFF111827), Color(0xFF2F7BFF), Color(0xFF6B7280)],
  ),
];

final List<OrderRecord> _seedOrders = [
  OrderRecord(
    id: 'TMC-1042-712',
    customerId: 'u1',
    customerName: 'Aarav Sharma',
    customerEmail: AppStore.demoCustomerEmail,
    customerPhone: '+91 98765 43210',
    address: '214 MG Road, Indiranagar, Bengaluru, KA 560038',
    sellerIds: const ['seller_pulse'],
    items: const [
      OrderLineItem(
        productId: 'a1',
        productName: 'boAt Airdopes Pulse',
        brand: 'boAt',
        condition: ProductCondition.brandNew,
        unitPrice: 1299,
        qty: 1,
        sellerId: 'seller_pulse',
        sellerName: 'Pulse Audio & Wearables',
      ),
    ],
    subtotal: 1299,
    discount: 0,
    delivery: 99,
    total: 1398,
    paymentMethod: PaymentMethod.upi,
    paymentStatus: 'Paid',
    transactionId: 'TMC_PAY_883124',
    status: OrderStatus.shipped,
    createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
  ),
];

final List<CustomerRequest> _seedRequests = [
  CustomerRequest(
    id: 'REQ-201',
    customerId: 'u1',
    type: RequestType.repair,
    customerName: 'Aarav Sharma',
    customerPhone: '+91 98765 43210',
    city: 'Bengaluru',
    deviceModel: 'iPhone 12 Pro',
    details: 'Battery drains fast (74% health) — need battery replacement quote.',
    budget: '₹3,000 – ₹5,000',
    status: RequestStatus.contacted,
    createdAt: DateTime.now().subtract(const Duration(hours: 8)),
  ),
];
