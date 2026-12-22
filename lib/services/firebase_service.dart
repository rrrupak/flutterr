import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';

/// Maps icon names safely to const Material Icons (avoids tree-shake issues).
class ProductIcons {
  static const Map<String, IconData> map = {
    'phone_iphone': Icons.phone_iphone,
    'smartphone': Icons.smartphone,
    'laptop_mac': Icons.laptop_mac,
    'laptop_chromebook': Icons.laptop_chromebook,
    'laptop': Icons.laptop,
    'watch': Icons.watch,
    'earbuds': Icons.earbuds,
    'headphones': Icons.headphones,
    'electrical_services': Icons.electrical_services,
    'phonelink_setup': Icons.phonelink_setup,
    'battery_charging_full': Icons.battery_charging_full,
    'mouse': Icons.mouse,
    'keyboard': Icons.keyboard,
  };

  static String codeFor(IconData icon) {
    for (final entry in map.entries) {
      if (entry.value.codePoint == icon.codePoint) return entry.key;
    }
    return 'smartphone';
  }

  static IconData fromCode(String? code) => map[code] ?? Icons.smartphone;
}

class FirebaseBackendService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'tmc-db',
  );

  CollectionReference<Map<String, dynamic>> get usersRef =>
      db.collection('users');
  CollectionReference<Map<String, dynamic>> get sellersRef =>
      db.collection('sellers');
  CollectionReference<Map<String, dynamic>> get productsRef =>
      db.collection('products');
  CollectionReference<Map<String, dynamic>> get ordersRef =>
      db.collection('orders');
  CollectionReference<Map<String, dynamic>> get requestsRef =>
      db.collection('requests');

  // ── User profile & roles ───────────────────────────────────────────────

  Future<UserAccount?> fetchUserProfile(String uid) async {
    final doc = await usersRef.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    final roleStr = (data['role'] as String?) ?? 'customer';
    final role = switch (roleStr) {
      'admin' => UserRole.admin,
      'seller' => UserRole.seller,
      _ => UserRole.customer,
    };
    return UserAccount(
      id: uid,
      name: (data['name'] as String?) ?? 'User',
      email: (data['email'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      role: role,
      businessTitle: data['businessTitle'] as String?,
      storeId: data['storeId'] as String?,
    );
  }

  Future<void> createCustomerProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
  }) async {
    await usersRef.doc(uid).set({
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'role': 'customer',
      'wishlist': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createSellerAccount({
    required String uid,
    required String ownerName,
    required String email,
    required String phone,
    required SellerProfile seller,
  }) async {
    // Write users/{uid} FIRST so firestore.rules getUserRole() sees role == 'seller'
    // when creating the public sellers/{uid} storefront document.
    await usersRef.doc(uid).set({
      'name': ownerName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'role': 'seller',
      'businessTitle': seller.storeName.trim(),
      'storeId': uid,
      'wishlist': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
    await sellersRef
        .doc(uid)
        .set(sellerToMap(seller, includeImmutable: true));
  }

  Stream<Set<String>> streamWishlist(String uid) {
    return usersRef.doc(uid).snapshots().map((doc) {
      final raw = doc.data()?['wishlist'];
      if (raw is List) {
        return raw.map((e) => e.toString()).toSet();
      }
      return <String>{};
    });
  }

  Future<void> saveWishlist(String uid, Set<String> wishIds) async {
    await usersRef.doc(uid).update({
      'wishlist': wishIds.toList(),
    });
  }

  // ── Public Seller Storefront Profiles ──────────────────────────────────

  Stream<List<SellerProfile>> streamSellers() {
    return sellersRef.snapshots().map((snap) {
      final items = snap.docs.map(sellerFromDoc).toList();
      items.sort((a, b) => b.rating.compareTo(a.rating));
      return items;
    });
  }

  Future<void> updateSellerProfile(SellerProfile seller) async {
    await sellersRef
        .doc(seller.id)
        .update(sellerToMap(seller, includeImmutable: false));
    // Also keep businessTitle synced on users/{uid}.
    await usersRef.doc(seller.id).update({'businessTitle': seller.storeName});
  }

  Future<void> createSellerProfile(SellerProfile seller) async {
    await sellersRef
        .doc(seller.id)
        .set(sellerToMap(seller, includeImmutable: true));
  }

  Future<void> seedSellersIfEmpty(List<SellerProfile> defaults) async {
    final existing = await sellersRef.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = db.batch();
    for (final s in defaults) {
      batch.set(sellersRef.doc(s.id), sellerToMap(s, includeImmutable: true));
    }
    await batch.commit();
  }

  // ── Products (public read, seller/admin write, customer stock decrement)

  Stream<List<Product>> streamProducts() {
    return productsRef.snapshots().map((snap) {
      final items = snap.docs.map((doc) => productFromDoc(doc)).toList();
      items.sort(
        (a, b) => (b.isFeatured ? 1 : 0).compareTo(a.isFeatured ? 1 : 0),
      );
      return items;
    });
  }

  Future<void> createProduct(Product p) async {
    await productsRef.doc(p.id).set(productToMap(p, includeImmutable: true));
  }

  Future<void> updateProduct(Product p) async {
    await productsRef.doc(p.id).update(productToMap(p, includeImmutable: false));
  }

  Future<void> deleteProduct(String id) async {
    await productsRef.doc(id).delete();
  }

  Future<void> seedProductsIfEmpty(List<Product> defaults) async {
    final existing = await productsRef.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = db.batch();
    for (final p in defaults) {
      batch.set(productsRef.doc(p.id), productToMap(p, includeImmutable: true));
    }
    await batch.commit();
  }

  // ── Orders (real-time multi-vendor sync) ───────────────────────────────

  Stream<List<OrderRecord>> streamAllOrders() {
    return ordersRef.snapshots().map((snap) {
      final list = snap.docs.map(orderFromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<OrderRecord>> streamSellerOrders(String sellerId) {
    return ordersRef
        .where('sellerIds', arrayContains: sellerId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(orderFromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<OrderRecord>> streamUserOrders(String uid) {
    return ordersRef
        .where('customerId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(orderFromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> createOrderAndDecrementStock(OrderRecord order) async {
    await db.runTransaction((tx) async {
      final productRefs = <String, DocumentReference<Map<String, dynamic>>>{};
      final currentStocks = <String, int>{};

      for (final item in order.items) {
        final ref = productsRef.doc(item.productId);
        final snap = await tx.get(ref);
        if (!snap.exists) {
          throw Exception('${item.productName} is no longer available.');
        }
        final stock = (snap.data()?['stock'] as num?)?.toInt() ?? 0;
        if (stock < item.qty) {
          throw Exception('Only $stock left for ${item.productName}.');
        }
        productRefs[item.productId] = ref;
        currentStocks[item.productId] = stock;
      }

      for (final item in order.items) {
        final ref = productRefs[item.productId]!;
        final nextStock = currentStocks[item.productId]! - item.qty;
        tx.update(ref, {'stock': nextStock});
      }

      tx.set(ordersRef.doc(order.id), orderToMap(order));
    });
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await ordersRef.doc(orderId).update({'status': status.name});
  }

  // ── Repair & Device Requests ───────────────────────────────────────────

  Stream<List<CustomerRequest>> streamAllRequests() {
    return requestsRef.snapshots().map((snap) {
      final list = snap.docs.map(requestFromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<CustomerRequest>> streamUserRequests(String uid) {
    return requestsRef
        .where('customerId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(requestFromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> createRequest(CustomerRequest req) async {
    await requestsRef.doc(req.id).set(requestToMap(req));
  }

  Future<void> updateRequestStatus(String id, RequestStatus status) async {
    await requestsRef.doc(id).update({'status': status.name});
  }

  // ── Serialization helpers ──────────────────────────────────────────────

  static Map<String, dynamic> sellerToMap(
    SellerProfile s, {
    bool includeImmutable = true,
  }) =>
      {
        if (includeImmutable) 'id': s.id,
        'ownerName': s.ownerName,
        'storeName': s.storeName,
        'bio': s.bio,
        'city': s.city,
        'phone': s.phone,
        'gstNumber': s.gstNumber,
        if (includeImmutable) 'rating': s.rating,
        if (includeImmutable) 'isVerified': s.isVerified,
        'accentColorHex': s.accentColorHex,
        if (includeImmutable) 'createdAt': FieldValue.serverTimestamp(),
      };

  static SellerProfile sellerFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    final ts = d['createdAt'];
    return SellerProfile(
      id: (d['id'] as String?) ?? doc.id,
      ownerName: (d['ownerName'] as String?) ?? 'Store Owner',
      storeName: (d['storeName'] as String?) ?? 'Seller Store',
      bio: (d['bio'] as String?) ?? '',
      city: (d['city'] as String?) ?? 'India',
      phone: (d['phone'] as String?) ?? '',
      gstNumber: d['gstNumber'] as String?,
      rating: (d['rating'] as num?)?.toDouble() ?? 4.8,
      isVerified: (d['isVerified'] as bool?) ?? true,
      accentColorHex: (d['accentColorHex'] as num?)?.toInt() ?? 0xFF2F7BFF,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  static Map<String, dynamic> productToMap(
    Product p, {
    bool includeImmutable = true,
  }) =>
      {
        if (includeImmutable) 'id': p.id,
        if (includeImmutable) 'sellerId': p.sellerId,
        'sellerName': p.sellerName,
        'sellerCity': p.sellerCity,
        'name': p.name,
        'brand': p.brand,
        'category': p.category,
        'description': p.description,
        'price': p.price,
        'oldPrice': p.oldPrice,
        'rating': p.rating,
        'reviews': p.reviews,
        'iconCode': ProductIcons.codeFor(p.icon),
        'colorHex': p.color.toARGB32(),
        'specs': p.specs,
        'optionColors': p.options.map((c) => c.toARGB32()).toList(),
        'condition': p.condition.name,
        'grade': p.grade,
        'batteryHealth': p.batteryHealth,
        'warrantyMonths': p.warrantyMonths,
        'stock': p.stock,
        'checksPassed': p.checksPassed,
        'isFeatured': p.isFeatured,
        'imageUrls': p.imageUrls,
        if (includeImmutable) 'createdAt': FieldValue.serverTimestamp(),
      };

  static Product productFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final condName = (d['condition'] as String?) ?? 'preOwned';
    final condition = ProductCondition.values.firstWhere(
      (c) => c.name == condName,
      orElse: () => ProductCondition.preOwned,
    );
    final rawSpecs = d['specs'];
    final specs = <String, String>{};
    if (rawSpecs is Map) {
      rawSpecs.forEach((k, v) => specs[k.toString()] = v.toString());
    }
    final rawColors = d['optionColors'];
    final optionColors = rawColors is List
        ? rawColors.map((e) => Color((e as num).toInt())).toList()
        : const <Color>[];
    final rawChecks = d['checksPassed'];
    final checks = rawChecks is List
        ? rawChecks.map((e) => e.toString()).toList()
        : List<String>.from(kInspectionChecks);
    final rawImages = d['imageUrls'];
    final imageUrls = rawImages is List
        ? rawImages.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : const <String>[];

    return Product(
      id: (d['id'] as String?) ?? doc.id,
      sellerId: (d['sellerId'] as String?) ?? 'seller_tmc',
      sellerName: (d['sellerName'] as String?) ?? 'The Mobile Chapter Official',
      sellerCity: (d['sellerCity'] as String?) ?? 'Pune',
      name: (d['name'] as String?) ?? '',
      brand: (d['brand'] as String?) ?? '',
      category: (d['category'] as String?) ?? 'Mobiles',
      description: (d['description'] as String?) ?? '',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (d['oldPrice'] as num?)?.toDouble() ?? 0,
      rating: (d['rating'] as num?)?.toDouble() ?? 4.8,
      reviews: (d['reviews'] as num?)?.toInt() ?? 0,
      icon: ProductIcons.fromCode(d['iconCode'] as String?),
      color: Color((d['colorHex'] as num?)?.toInt() ?? 0xFF5CC8FF),
      specs: specs,
      options: optionColors,
      condition: condition,
      grade: (d['grade'] as String?) ?? 'A',
      batteryHealth: (d['batteryHealth'] as num?)?.toInt(),
      warrantyMonths: (d['warrantyMonths'] as num?)?.toInt() ?? 6,
      stock: (d['stock'] as num?)?.toInt() ?? 0,
      checksPassed: checks,
      isFeatured: (d['isFeatured'] as bool?) ?? false,
      imageUrls: imageUrls,
    );
  }

  static Map<String, dynamic> orderToMap(OrderRecord o) => {
        'id': o.id,
        'customerId': o.customerId,
        'customerName': o.customerName,
        'customerEmail': o.customerEmail,
        'customerPhone': o.customerPhone,
        'address': o.address,
        'sellerIds': o.resolvedSellerIds,
        'items': o.items
            .map(
              (i) => {
                'productId': i.productId,
                'productName': i.productName,
                'brand': i.brand,
                'condition': i.condition.name,
                'unitPrice': i.unitPrice,
                'qty': i.qty,
                'sellerId': i.sellerId,
                'sellerName': i.sellerName,
              },
            )
            .toList(),
        'subtotal': o.subtotal,
        'discount': o.discount,
        'delivery': o.delivery,
        'total': o.total,
        'paymentMethod': o.paymentMethod.name,
        'paymentStatus': o.paymentStatus,
        'transactionId': o.transactionId,
        'status': o.status.name,
        'emiMonths': o.emiMonths,
        'createdAt': FieldValue.serverTimestamp(),
      };

  static OrderRecord orderFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final rawItems = (d['items'] as List?) ?? [];
    final items = rawItems.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      final condName = (m['condition'] as String?) ?? 'preOwned';
      return OrderLineItem(
        productId: (m['productId'] as String?) ?? '',
        productName: (m['productName'] as String?) ?? '',
        brand: (m['brand'] as String?) ?? '',
        condition: ProductCondition.values.firstWhere(
          (c) => c.name == condName,
          orElse: () => ProductCondition.preOwned,
        ),
        unitPrice: (m['unitPrice'] as num?)?.toDouble() ?? 0,
        qty: (m['qty'] as num?)?.toInt() ?? 1,
        sellerId: (m['sellerId'] as String?) ?? 'seller_tmc',
        sellerName: (m['sellerName'] as String?) ?? 'The Mobile Chapter Official',
      );
    }).toList();

    final rawSellerIds = (d['sellerIds'] as List?) ?? [];
    final sellerIds = rawSellerIds.map((e) => e.toString()).toList();
    final pmName = (d['paymentMethod'] as String?) ?? 'upi';
    final statusName = (d['status'] as String?) ?? 'pending';
    final ts = d['createdAt'];

    return OrderRecord(
      id: (d['id'] as String?) ?? doc.id,
      customerId: (d['customerId'] as String?) ?? '',
      customerName: (d['customerName'] as String?) ?? '',
      customerEmail: (d['customerEmail'] as String?) ?? '',
      customerPhone: (d['customerPhone'] as String?) ?? '',
      address: (d['address'] as String?) ?? '',
      items: items,
      sellerIds: sellerIds,
      subtotal: (d['subtotal'] as num?)?.toDouble() ?? 0,
      discount: (d['discount'] as num?)?.toDouble() ?? 0,
      delivery: (d['delivery'] as num?)?.toDouble() ?? 0,
      total: (d['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == pmName,
        orElse: () => PaymentMethod.upi,
      ),
      paymentStatus: (d['paymentStatus'] as String?) ?? 'Paid',
      transactionId: (d['transactionId'] as String?) ?? '',
      status: OrderStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => OrderStatus.pending,
      ),
      emiMonths: (d['emiMonths'] as num?)?.toInt(),
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  static Map<String, dynamic> requestToMap(CustomerRequest r) => {
        'id': r.id,
        'customerId': r.customerId,
        'type': r.type.name,
        'customerName': r.customerName,
        'customerPhone': r.customerPhone,
        'city': r.city,
        'deviceModel': r.deviceModel,
        'details': r.details,
        'budget': r.budget,
        'status': r.status.name,
        'createdAt': FieldValue.serverTimestamp(),
      };

  static CustomerRequest requestFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    final typeName = (d['type'] as String?) ?? 'sourcing';
    final statusName = (d['status'] as String?) ?? 'newRequest';
    final ts = d['createdAt'];

    return CustomerRequest(
      id: (d['id'] as String?) ?? doc.id,
      customerId: (d['customerId'] as String?) ?? '',
      type: RequestType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => RequestType.sourcing,
      ),
      customerName: (d['customerName'] as String?) ?? '',
      customerPhone: (d['customerPhone'] as String?) ?? '',
      city: (d['city'] as String?) ?? '',
      deviceModel: (d['deviceModel'] as String?) ?? '',
      details: (d['details'] as String?) ?? '',
      budget: (d['budget'] as String?) ?? '',
      status: RequestStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => RequestStatus.newRequest,
      ),
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
