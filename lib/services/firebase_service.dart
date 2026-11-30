import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:textiles/models/address.dart';
import 'package:textiles/models/cart_item.dart';
import 'package:textiles/models/category.dart';
import 'package:textiles/models/coupon.dart';
import 'package:textiles/models/customer.dart';
import 'package:textiles/models/order.dart';
import 'package:textiles/models/payment_record.dart';
import 'package:textiles/models/product.dart';
import 'package:textiles/models/review.dart';
import 'package:textiles/models/store_banner.dart';

/// Centralised Firestore data-access layer.
///
/// All methods are static so screens and repositories can call them without
/// constructor injection. The [_db] singleton is the only Firestore handle.
class FirebaseService {
  FirebaseService._();

  static final _db = FirebaseFirestore.instance;

  // ─── Collection references ─────────────────────────────────────────────────
  static CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');
  static CollectionReference<Map<String, dynamic>> get _categories =>
      _db.collection('categories');
  static CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('orders');
  static CollectionReference<Map<String, dynamic>> get _customers =>
      _db.collection('customers');
  static CollectionReference<Map<String, dynamic>> get _coupons =>
      _db.collection('coupons');
  static CollectionReference<Map<String, dynamic>> get _banners =>
      _db.collection('banners');
  static CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection('reviews');
  static DocumentReference<Map<String, dynamic>> get _settings =>
      _db.collection('settings').doc('store');

  static CollectionReference<Map<String, dynamic>> _userCart(String uid) =>
      _db.collection('users').doc(uid).collection('cart');
  static CollectionReference<Map<String, dynamic>> _userAddresses(
    String uid,
  ) => _db.collection('users').doc(uid).collection('addresses');
  static CollectionReference<Map<String, dynamic>> _userWishlist(
    String uid,
  ) => _db.collection('users').doc(uid).collection('wishlist');

  // ─── Products ──────────────────────────────────────────────────────────────

  /// Live stream of all products.
  static Stream<List<Product>> streamProducts() =>
      _products.orderBy('name').snapshots().map(
        (s) => s.docs.map((d) => _productFromDoc(d)).toList(),
      );

  /// Fetch all products once.
  static Future<List<Product>> fetchProducts() async {
    final s = await _products.orderBy('name').get();
    return s.docs.map(_productFromDoc).toList();
  }

  /// Add a new product; returns the generated document ID.
  static Future<String> addProduct(Product p) async {
    final docRef = p.id.isNotEmpty ? _products.doc(p.id) : _products.doc();
    await docRef.set(_productToMap(p));
    return docRef.id;
  }

  /// Update a product by its Firestore document ID.
  static Future<void> updateProduct(String docId, Product p) =>
      _products.doc(docId).set(_productToMap(p), SetOptions(merge: true));

  /// Delete a product by its Firestore document ID.
  static Future<void> deleteProduct(String docId) =>
      _products.doc(docId).delete();

  // ─── Categories ────────────────────────────────────────────────────────────

  static Stream<List<StoreCategory>> streamCategories() =>
      _categories.orderBy('order').snapshots().map(
        (s) => s.docs.map(_categoryFromDoc).toList(),
      );

  static Future<List<StoreCategory>> fetchCategories() async {
    final s = await _categories.orderBy('order').get();
    return s.docs.map(_categoryFromDoc).toList();
  }

  static Future<void> addCategory(StoreCategory c) =>
      _categories.doc(c.id).set(c.toJson(), SetOptions(merge: true));

  static Future<void> deleteCategory(String id) =>
      _categories.doc(id).delete();

  // ─── Orders ────────────────────────────────────────────────────────────────

  /// Stream ALL orders (admin view).
  static Stream<List<ShopOrder>> streamAllOrders() =>
      _orders.orderBy('placedAt', descending: true).snapshots().map(
        (s) => s.docs.map(_orderFromDoc).toList(),
      );

  /// Stream orders for a specific customer.
  static Stream<List<ShopOrder>> streamCustomerOrders(String customerId) =>
      _orders
          .where('customerId', isEqualTo: customerId)
          .orderBy('placedAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(_orderFromDoc).toList());

  /// Place a new order; returns the generated order ID.
  static Future<String> placeOrder(ShopOrder order) async {
    final orderId = order.id.isNotEmpty
        ? order.id
        : 'TX${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}';
    final orderWithId = order.copyWith(id: orderId);
    final map = _orderToMap(orderWithId);
    await _orders.doc(orderId).set(map);
    return orderId;
  }

  /// Update the status of an existing order.
  static Future<void> updateOrderStatus(
    String docId,
    OrderStatus status,
  ) async {
    final now = DateTime.now();
    await _orders.doc(docId).update({
      'status': status.wire,
      'timeline.${status.wire}': now.toIso8601String(),
    });
  }

  // ─── Customers ─────────────────────────────────────────────────────────────

  static Stream<List<Customer>> streamCustomers() =>
      _customers.orderBy('joinedOn', descending: true).snapshots().map(
        (s) => s.docs.map(_customerFromDoc).toList(),
      );

  static Future<void> upsertCustomer(Customer c) =>
      _customers.doc(c.id).set(c.toJson(), SetOptions(merge: true));

  static Future<Customer?> fetchCustomer(String uid) async {
    final doc = await _customers.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return _customerFromDoc(doc);
  }

  // ─── Coupons ───────────────────────────────────────────────────────────────

  static Stream<List<Coupon>> streamCoupons() =>
      _coupons.snapshots().map((s) => s.docs.map(_couponFromDoc).toList());

  static Future<List<Coupon>> fetchCoupons() async {
    final s = await _coupons.get();
    return s.docs.map(_couponFromDoc).toList();
  }

  static Future<void> addCoupon(Coupon c) =>
      _coupons.doc(c.code).set(c.toJson());

  static Future<void> updateCoupon(String code, {required bool active}) =>
      _coupons.doc(code).update({'active': active});

  static Future<void> deleteCoupon(String code) =>
      _coupons.doc(code).delete();

  // ─── Banners ───────────────────────────────────────────────────────────────

  static Stream<List<StoreBanner>> streamBanners() =>
      _banners.where('active', isEqualTo: true).snapshots().map(
        (s) => s.docs.map(_bannerFromDoc).toList(),
      );

  static Future<void> upsertBanner(StoreBanner b) =>
      _banners.doc(b.id).set(b.toJson(), SetOptions(merge: true));

  // ─── Reviews ───────────────────────────────────────────────────────────────

  static Stream<List<ProductReview>> streamReviews() =>
      _reviews.orderBy('date', descending: true).snapshots().map(
        (s) => s.docs.map(_reviewFromDoc).toList(),
      );

  static Future<void> addReview(ProductReview r) =>
      _reviews.doc(r.id).set(r.toJson());

  static Future<void> updateReviewStatus(
    String id,
    ReviewStatus status,
  ) => _reviews.doc(id).update({'status': status.name});

  // ─── Store Settings ────────────────────────────────────────────────────────

  static Stream<Map<String, dynamic>> streamSettings() =>
      _settings.snapshots().map((doc) => doc.data() ?? {});

  static Future<void> updateSettings(Map<String, dynamic> data) =>
      _settings.set(data, SetOptions(merge: true));

  // ─── User Cart ─────────────────────────────────────────────────────────────

  static Stream<List<CartItem>> streamCart(String uid) =>
      _userCart(uid).snapshots().map(
        (s) => s.docs.map((d) => CartItem.fromJson(d.data())).toList(),
      );

  static Future<void> setCartItem(String uid, CartItem item) =>
      _userCart(uid).doc(item.productId).set(item.toJson());

  static Future<void> removeCartItem(String uid, String productId) =>
      _userCart(uid).doc(productId).delete();

  static Future<void> clearCart(String uid) async {
    final batch = _db.batch();
    final docs = await _userCart(uid).get();
    for (final doc in docs.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ─── User Addresses ────────────────────────────────────────────────────────

  static Stream<List<Address>> streamAddresses(String uid) =>
      _userAddresses(uid).snapshots().map(
        (s) => s.docs.map((d) => Address.fromJson(d.data())).toList(),
      );

  static Future<void> upsertAddress(String uid, Address a) =>
      _userAddresses(uid).doc(a.id).set(a.toJson());

  static Future<void> deleteAddress(String uid, String id) =>
      _userAddresses(uid).doc(id).delete();

  // ─── User Wishlist ─────────────────────────────────────────────────────────

  static Stream<List<String>> streamWishlist(String uid) =>
      _userWishlist(uid).snapshots().map(
        (s) => s.docs.map((d) => d.id).toList(),
      );

  static Future<void> addToWishlist(String uid, String productId) =>
      _userWishlist(uid).doc(productId).set({'productId': productId});

  static Future<void> removeFromWishlist(String uid, String productId) =>
      _userWishlist(uid).doc(productId).delete();

  // ─── Payment Records ───────────────────────────────────────────────────────

  static Future<void> addPaymentRecord(PaymentRecord p) =>
      _db.collection('payments').doc(p.id).set(p.toJson());

  static Stream<List<PaymentRecord>> streamPayments() =>
      _db
          .collection('payments')
          .orderBy('date', descending: true)
          .snapshots()
          .map(
            (s) => s.docs
                .map((d) => _paymentFromDoc(d))
                .toList(),
          );

  // ─── Analytics Aggregates ──────────────────────────────────────────────────

  /// Fetch store headline stats from settings doc.
  static Future<Map<String, dynamic>> fetchHeadlines() async {
    final doc = await _settings.get();
    return doc.data() ?? {};
  }

  // ─── Parsers ───────────────────────────────────────────────────────────────

  static Product _productFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return Product(
      id: doc.id,
      name: d['name'] as String? ?? '',
      category: d['category'] as String? ?? '',
      price: (d['price'] as num).toDouble(),
      compareAtPrice: d['compareAtPrice'] != null
          ? (d['compareAtPrice'] as num).toDouble()
          : null,
      stock: (d['stock'] as num? ?? 0).toInt(),
      lowStockAt: (d['lowStockAt'] as num? ?? 20).toInt(),
      rating: (d['rating'] as num? ?? 4.5).toDouble(),
      reviewCount: (d['reviewCount'] as num? ?? 0).toInt(),
      description: d['description'] as String? ?? '',
      image: d['image'] as String? ?? '',
      isNew: d['isNew'] as bool? ?? false,
      weeklySales: (d['weeklySales'] as num? ?? 0).toInt(),
      subtitle: d['subtitle'] as String? ?? '',
    );
  }

  static Map<String, dynamic> _productToMap(Product p) => {
        'name': p.name,
        'category': p.category,
        'price': p.price,
        'compareAtPrice': p.compareAtPrice,
        'stock': p.stock,
        'lowStockAt': p.lowStockAt,
        'rating': p.rating,
        'reviewCount': p.reviewCount,
        'description': p.description,
        'image': p.image,
        'isNew': p.isNew,
        'weeklySales': p.weeklySales,
        'subtitle': p.subtitle,
      };

  static StoreCategory _categoryFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return StoreCategory.fromFirestore(
      id: doc.id,
      name: d['name'] as String? ?? '',
      blurb: d['blurb'] as String? ?? '',
      onHome: d['onHome'] as bool? ?? false,
      onGrid: d['onGrid'] as bool? ?? false,
      image: d['image'] as String?,
      order: (d['order'] as num? ?? 99).toInt(),
    );
  }

  static ShopOrder _orderFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    final lines = (d['lines'] as List<dynamic>? ?? [])
        .map((l) => OrderLine.fromJson(l as Map<String, dynamic>))
        .toList();
    final statusStr = d['status'] as String? ?? 'pending';
    final status = OrderStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => OrderStatus.pending,
    );
    final timelineRaw = d['timeline'] as Map<String, dynamic>? ?? {};
    final timeline = <OrderStatus, DateTime>{};
    for (final e in timelineRaw.entries) {
      final s = OrderStatus.values.firstWhere(
        (s) => s.name == e.key,
        orElse: () => OrderStatus.pending,
      );
      timeline[s] = DateTime.parse(e.value as String);
    }
    return ShopOrder(
      id: doc.id,
      customerId: d['customerId'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      placedAt: DateTime.parse(d['placedAt'] as String),
      status: status,
      lines: lines,
      shipping: (d['shipping'] as num? ?? 0).toDouble(),
      tax: (d['tax'] as num? ?? 0).toDouble(),
      paymentMethod: d['paymentMethod'] as String? ?? '',
      paymentStatus: d['paymentStatus'] as String? ?? '',
      address: d['address'] as String? ?? '',
      timeline: timeline,
    );
  }

  static Map<String, dynamic> _orderToMap(ShopOrder o) {
    final timeline = <String, String>{};
    for (final e in o.timeline.entries) {
      timeline[e.key.name] = e.value.toIso8601String();
    }
    return {
      'customerId': o.customerId,
      'customerName': o.customerName,
      'placedAt': o.placedAt.toIso8601String(),
      'status': o.status.wire,
      'lines': o.lines.map((l) => l.toJson()).toList(),
      'shipping': o.shipping,
      'tax': o.tax,
      'paymentMethod': o.paymentMethod,
      'paymentStatus': o.paymentStatus,
      'address': o.address,
      'total': o.total,
      'timeline': timeline,
    };
  }

  static Customer _customerFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return Customer(
      id: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      joinedOn: DateTime.parse(
        d['joinedOn'] as String? ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  static Coupon _couponFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return Coupon(
      code: doc.id,
      percent: (d['percent'] as num? ?? 0).toInt(),
      minOrder: (d['minOrder'] as num? ?? 0).toDouble(),
      validTill: DateTime.parse(d['validTill'] as String),
      active: d['active'] as bool? ?? true,
      freeShipping: d['freeShipping'] as bool? ?? false,
    );
  }

  static StoreBanner _bannerFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return StoreBanner(
      id: doc.id,
      eyebrow: d['eyebrow'] as String? ?? '',
      title: d['title'] as String? ?? '',
      action: d['action'] as String? ?? '',
      image: d['image'] as String? ?? '',
      active: d['active'] as bool? ?? true,
    );
  }

  static ProductReview _reviewFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    final statusStr = d['status'] as String? ?? 'pending';
    final status = ReviewStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => ReviewStatus.pending,
    );
    return ProductReview(
      id: doc.id,
      productName: d['productName'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      date: DateTime.parse(
        d['date'] as String? ?? DateTime.now().toIso8601String(),
      ),
      stars: (d['stars'] as num? ?? 5).toInt(),
      comment: d['comment'] as String? ?? '',
      status: status,
    );
  }

  static PaymentRecord _paymentFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return PaymentRecord(
      id: doc.id,
      customerName: d['customerName'] as String? ?? '',
      date: DateTime.parse(d['date'] as String),
      amount: (d['amount'] as num? ?? 0).toDouble(),
      status: d['status'] as String? ?? '',
    );
  }
}
