import 'package:flutter/material.dart';

enum UserRole { customer, seller, admin }

class UserAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? businessTitle;
  final String? storeId;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.businessTitle,
    this.storeId,
  });

  bool get isBusiness => role == UserRole.seller || role == UserRole.admin;
}

/// Public Amazon-style business storefront profile shown to customers.
class SellerProfile {
  final String id; // same as owner Firebase Auth UID
  final String ownerName;
  final String storeName;
  final String bio;
  final String city;
  final String phone;
  final String? gstNumber;
  final double rating;
  final bool isVerified;
  final int accentColorHex;
  final DateTime createdAt;

  const SellerProfile({
    required this.id,
    required this.ownerName,
    required this.storeName,
    required this.bio,
    required this.city,
    required this.phone,
    this.gstNumber,
    this.rating = 4.8,
    this.isVerified = true,
    this.accentColorHex = 0xFF2F7BFF,
    required this.createdAt,
  });

  Color get accentColor => Color(accentColorHex);

  SellerProfile copyWith({
    String? ownerName,
    String? storeName,
    String? bio,
    String? city,
    String? phone,
    String? gstNumber,
    double? rating,
    bool? isVerified,
    int? accentColorHex,
  }) {
    return SellerProfile(
      id: id,
      ownerName: ownerName ?? this.ownerName,
      storeName: storeName ?? this.storeName,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      gstNumber: gstNumber ?? this.gstNumber,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      createdAt: createdAt,
    );
  }
}

enum ProductCondition {
  preOwned('Pre-owned', Color(0xFF5CC8FF)),
  refurbished('Refurbished', Color(0xFF3CF0B5)),
  brandNew('Brand New', Color(0xFF818CF8));

  final String label;
  final Color color;
  const ProductCondition(this.label, this.color);
}

const List<String> kCategories = [
  'All',
  'Mobiles',
  'Laptops',
  'Audio',
  'Wearables',
  'Accessories',
];

const List<String> kInspectionChecks = [
  'Screen & display',
  'Battery health',
  'Cameras & speakers',
  'Network & SIM',
];

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String description;
  final double price;
  final double oldPrice;
  final double rating;
  final int reviews;
  final IconData icon;
  final Color color;
  final Map<String, String> specs;
  final List<Color> options;
  final ProductCondition condition;
  final String grade; // e.g., A+, A, B, Sealed
  final int? batteryHealth; // e.g., 94 (for phones/laptops)
  final int warrantyMonths;
  final int stock;
  final List<String> checksPassed;
  final bool isFeatured;
  // Multi-vendor seller attribution (Amazon-style "Sold by ...")
  final String sellerId;
  final String sellerName;
  final String sellerCity;
  // Optional product media: device-uploaded compressed data URLs or https URLs.
  final List<String> imageUrls;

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
    required this.condition,
    required this.grade,
    this.batteryHealth,
    this.warrantyMonths = 6,
    this.stock = 5,
    this.checksPassed = kInspectionChecks,
    this.isFeatured = false,
    this.sellerId = 'seller_tmc',
    this.sellerName = 'The Mobile Chapter Official',
    this.sellerCity = 'Pune',
    this.imageUrls = const [],
  });

  int get discount {
    if (oldPrice <= price || oldPrice == 0) return 0;
    return ((1 - price / oldPrice) * 100).round();
  }

  bool get inStock => stock > 0;

  Product copyWith({
    String? name,
    String? brand,
    String? category,
    String? description,
    double? price,
    double? oldPrice,
    double? rating,
    int? reviews,
    IconData? icon,
    Color? color,
    Map<String, String>? specs,
    List<Color>? options,
    ProductCondition? condition,
    String? grade,
    int? batteryHealth,
    bool clearBatteryHealth = false,
    int? warrantyMonths,
    int? stock,
    List<String>? checksPassed,
    bool? isFeatured,
    String? sellerId,
    String? sellerName,
    String? sellerCity,
    List<String>? imageUrls,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      specs: specs ?? this.specs,
      options: options ?? this.options,
      condition: condition ?? this.condition,
      grade: grade ?? this.grade,
      batteryHealth:
          clearBatteryHealth ? null : (batteryHealth ?? this.batteryHealth),
      warrantyMonths: warrantyMonths ?? this.warrantyMonths,
      stock: stock ?? this.stock,
      checksPassed: checksPassed ?? this.checksPassed,
      isFeatured: isFeatured ?? this.isFeatured,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerCity: sellerCity ?? this.sellerCity,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }
}

enum PaymentMethod {
  upi(
    'UPI',
    'GPay, PhonePe, Paytm & UPI ID',
    Icons.account_balance_wallet_outlined,
  ),
  card(
    'Credit / Debit Card',
    'Visa, Mastercard, RuPay',
    Icons.credit_card_outlined,
  ),
  netBanking(
    'Net Banking',
    'HDFC, ICICI, SBI, Axis & more',
    Icons.account_balance_outlined,
  ),
  emi(
    'No-Cost EMI',
    '3, 6 or 9 monthly instalments',
    Icons.calendar_month_outlined,
  ),
  cod(
    'Cash on Delivery',
    'Pay when your device arrives',
    Icons.payments_outlined,
  );

  final String title;
  final String subtitle;
  final IconData icon;
  const PaymentMethod(this.title, this.subtitle, this.icon);
}

enum OrderStatus {
  pending('Pending', Color(0xFFF59E0B)),
  confirmed('Confirmed', Color(0xFF5CC8FF)),
  shipped('Shipped', Color(0xFF818CF8)),
  delivered('Delivered', Color(0xFF3CF0B5)),
  cancelled('Cancelled', Color(0xFFEF4444));

  final String label;
  final Color color;
  const OrderStatus(this.label, this.color);
}

class OrderLineItem {
  final String productId;
  final String productName;
  final String brand;
  final ProductCondition condition;
  final double unitPrice;
  final int qty;
  final String sellerId;
  final String sellerName;

  const OrderLineItem({
    required this.productId,
    required this.productName,
    required this.brand,
    required this.condition,
    required this.unitPrice,
    required this.qty,
    this.sellerId = 'seller_tmc',
    this.sellerName = 'The Mobile Chapter Official',
  });

  double get lineTotal => unitPrice * qty;
}

class OrderRecord {
  final String id;
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String address;
  final List<OrderLineItem> items;
  final List<String> sellerIds;
  final double subtotal;
  final double discount;
  final double delivery;
  final double total;
  final PaymentMethod paymentMethod;
  final String paymentStatus; // Paid / Pay on Delivery
  final String transactionId;
  final OrderStatus status;
  final DateTime createdAt;
  final int? emiMonths;

  const OrderRecord({
    required this.id,
    this.customerId = '',
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.address,
    required this.items,
    this.sellerIds = const [],
    required this.subtotal,
    required this.discount,
    required this.delivery,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.transactionId,
    required this.status,
    required this.createdAt,
    this.emiMonths,
  });

  List<String> get resolvedSellerIds {
    if (sellerIds.isNotEmpty) return sellerIds;
    return items.map((e) => e.sellerId).toSet().toList();
  }

  double totalForSeller(String sellerId) {
    return items
        .where((i) => i.sellerId == sellerId)
        .fold(0.0, (sum, i) => sum + i.lineTotal);
  }

  OrderRecord copyWith({OrderStatus? status}) {
    return OrderRecord(
      id: id,
      customerId: customerId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      address: address,
      items: items,
      sellerIds: sellerIds,
      subtotal: subtotal,
      discount: discount,
      delivery: delivery,
      total: total,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      transactionId: transactionId,
      status: status ?? this.status,
      createdAt: createdAt,
      emiMonths: emiMonths,
    );
  }
}

enum RequestType {
  repair('Mobile Repair', Icons.build_outlined, Color(0xFFF59E0B)),
  sourcing('Device Request', Icons.search_outlined, Color(0xFF5CC8FF));

  final String label;
  final IconData icon;
  final Color color;
  const RequestType(this.label, this.icon, this.color);
}

enum RequestStatus {
  newRequest('New', Color(0xFF5CC8FF)),
  contacted('Contacted', Color(0xFFF59E0B)),
  completed('Completed', Color(0xFF3CF0B5));

  final String label;
  final Color color;
  const RequestStatus(this.label, this.color);
}

class CustomerRequest {
  final String id;
  final String customerId;
  final RequestType type;
  final String customerName;
  final String customerPhone;
  final String city;
  final String deviceModel;
  final String details;
  final String budget;
  final RequestStatus status;
  final DateTime createdAt;

  const CustomerRequest({
    required this.id,
    this.customerId = '',
    required this.type,
    required this.customerName,
    required this.customerPhone,
    required this.city,
    required this.deviceModel,
    required this.details,
    required this.budget,
    required this.status,
    required this.createdAt,
  });

  CustomerRequest copyWith({RequestStatus? status}) {
    return CustomerRequest(
      id: id,
      customerId: customerId,
      type: type,
      customerName: customerName,
      customerPhone: customerPhone,
      city: city,
      deviceModel: deviceModel,
      details: details,
      budget: budget,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
