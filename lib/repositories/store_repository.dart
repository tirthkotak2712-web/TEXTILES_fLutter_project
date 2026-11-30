import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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
import 'package:textiles/core/validators.dart';
import 'package:textiles/resources/app_text.dart';
import 'package:textiles/services/auth_service.dart';
import 'package:textiles/services/firebase_service.dart';
import 'package:textiles/services/seed_service.dart';

class StoreNotification {
  const StoreNotification({
    required this.id,
    required this.audience,
    required this.title,
    required this.message,
    required this.sendAt,
  });

  final String id;
  final String audience;
  final String title;
  final String message;
  final DateTime sendAt;
}

/// The central state manager for the TEXTILES app.
///
/// All data is backed by Cloud Firestore. Real-time Firestore streams are
/// listened to and mirrored into local lists, then [notifyListeners] is
/// called so that Provider-powered widgets rebuild automatically.
class StoreRepository extends ChangeNotifier {
  StoreRepository() {
    _init();
  }

  // ─── Live data lists (backed by original seed data & synced with Firestore) ──
  final List<Product> _products = List.from(SeedService.initialProducts);
  final List<ShopOrder> _orders = List.from(SeedService.initialOrders);
  final List<Customer> _customers = List.from(SeedService.initialCustomers);
  final List<ProductReview> _reviews = List.from(SeedService.initialReviews);
  final List<Coupon> _coupons = List.from(SeedService.initialCoupons);
  final List<Address> _addresses = [];
  final List<PaymentRecord> _payments = List.from(SeedService.initialPayments);
  final List<StoreBanner> _banners = List.from(SeedService.initialBanners);
  final List<CartItem> _cart = [];
  final List<String> _wishlist = [];
  final List<StoreNotification> _notifications = [];
  // Recent searches — initialized with original demo categories
  final List<String> _recentSearches = [
    'T-Shirts',
    'Shirts',
    'Pants',
    'Short',
    'Winter',
  ];

  // ─── Categories ─────────────────────────────────────────────────────────────
  final List<StoreCategory> _categories = List.from(SeedService.initialCategories);

  // ─── Session ───────────────────────────────────────────────────────────────
  String? _sessionName;
  String? _sessionEmail;
  String? _sessionPhone;
  bool _isAdmin = false;
  String? _customerId; // Firebase Auth UID (or Firestore doc id for admin)
  int _tabIndex = 0;
  String? _appliedCoupon;
  String? _selectedAddressId;
  String _paymentMethod = 'UPI';
  String? _lastOrderId;
  bool _isLoading = false;
  String? _error;

  // ─── Store settings (from Firestore / baseline) ───────────────────────────
  double _shippingFee = 199;
  double _taxRate = 0.05;
  String _currency = 'INR (₹)';
  double _headlineRevenue = 245890;
  int _headlineOrders = 1248;
  int _headlineCustomers = 2356;
  int _headlineProducts = 356;
  int _headlinePending = 84;
  int _headlineLowStock = 23;

  static const _seedOrderIds = {
    'TX123456789',
    'TX123456788',
    'TX123456707',
    'TX123456786',
  };

  // ─── Dynamic store metrics (Firestore baseline + live increments) ─────────
  double get totalRevenue {
    final extra = _orders
        .where((o) => !_seedOrderIds.contains(o.id) && o.status != OrderStatus.cancelled)
        .fold<double>(0, (sum, o) => sum + o.total);
    if (_headlineRevenue > 0) return _headlineRevenue + extra;
    return _orders.fold<double>(0, (sum, o) => sum + o.total);
  }

  int get totalOrdersCount {
    if (_headlineOrders > 0) {
      return _headlineOrders + _orders.where((o) => !_seedOrderIds.contains(o.id)).length;
    }
    return _orders.length;
  }

  int get totalCustomersCount {
    if (_headlineCustomers > 0) {
      final extra = _customers.length > 5 ? _customers.length - 5 : 0;
      return _headlineCustomers + extra;
    }
    return _customers.length;
  }

  int get totalProductsCount {
    if (_headlineProducts > 0) {
      final extra = _products.length > 32 ? _products.length - 32 : 0;
      return _headlineProducts + extra;
    }
    return _products.length;
  }

  int get pendingOrdersCount {
    if (_headlinePending > 0) {
      final extraPending = _orders
          .where((o) => o.status == OrderStatus.pending && !_seedOrderIds.contains(o.id))
          .length;
      return _headlinePending + extraPending;
    }
    return _orders.where((o) => o.status == OrderStatus.pending).length;
  }

  int get lowStockProductsCount {
    final liveLow = _products.where((p) => p.isLowStock).length;
    if (_headlineLowStock > 0) {
      final extra = liveLow > 5 ? liveLow - 5 : 0;
      return _headlineLowStock + extra;
    }
    return liveLow;
  }

  int salesCountFor(Product product) {
    final liveQty = _orders
        .where((o) => o.status != OrderStatus.cancelled && !_seedOrderIds.contains(o.id))
        .expand((o) => o.lines)
        .where((l) => l.productId == product.id)
        .fold<int>(0, (sum, l) => sum + l.quantity);
    return product.weeklySales + liveQty;
  }

  // ─── Firestore subscriptions ───────────────────────────────────────────────
  StreamSubscription<List<Product>>? _productsSub;
  StreamSubscription<List<StoreCategory>>? _categoriesSub;
  StreamSubscription<List<ShopOrder>>? _ordersSub;
  StreamSubscription<List<Customer>>? _customersSub;
  StreamSubscription<List<ProductReview>>? _reviewsSub;
  StreamSubscription<List<Coupon>>? _couponsSub;
  StreamSubscription<List<StoreBanner>>? _bannersSub;
  StreamSubscription<List<PaymentRecord>>? _paymentsSub;
  StreamSubscription<Map<String, dynamic>>? _settingsSub;
  // User-specific subscriptions (set up after sign-in)
  StreamSubscription<List<CartItem>>? _cartSub;
  StreamSubscription<List<Address>>? _addressesSub;
  StreamSubscription<List<String>>? _wishlistSub;

  // ─── Public getters ────────────────────────────────────────────────────────
  List<Product> get products => List.unmodifiable(_products);
  List<ShopOrder> get orders => List.unmodifiable(_orders);
  List<Customer> get customers => List.unmodifiable(_customers);
  List<ProductReview> get reviews => List.unmodifiable(_reviews);
  List<Coupon> get coupons => List.unmodifiable(_coupons);
  List<Address> get addresses => List.unmodifiable(_addresses);
  List<PaymentRecord> get payments => List.unmodifiable(_payments);
  List<StoreBanner> get banners => List.unmodifiable(_banners);
  List<CartItem> get cart => List.unmodifiable(_cart);
  List<String> get wishlistIds => List.unmodifiable(_wishlist);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  List<StoreNotification> get notifications =>
      List.unmodifiable(_notifications);
  List<StoreCategory> get categories => List.unmodifiable(_categories);

  StoreBanner? get activeBanner =>
      _banners.where((banner) => banner.active).firstOrNull;

  bool get isAdmin => _isAdmin;
  String get sessionName => _sessionName ?? 'Guest';
  String get sessionEmail => _sessionEmail ?? '';
  String get sessionPhone => _sessionPhone ?? '';
  String? get customerId => _customerId;
  int get tabIndex => _tabIndex;
  String? get appliedCouponCode => _appliedCoupon;
  String? get selectedAddressId => _selectedAddressId;
  String get paymentMethod => _paymentMethod;
  String? get lastOrderId => _lastOrderId;
  double get shippingFee => _shippingFee;
  double get taxRate => _taxRate;
  String get currency => _currency;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSignedIn => _sessionEmail != null;

  // ─── Initialise ────────────────────────────────────────────────────────────

  void _init() {
    _listenToPublicCollections();
    _checkInitialAuth();
  }

  void _checkInitialAuth() {
    final current = AuthService.currentUser;
    if (current != null) {
      if (current.email?.toLowerCase() == AppText.demoAdminEmail.toLowerCase()) {
        _signIn(
          name: 'Admin',
          email: AppText.demoAdminEmail,
          phone: '',
          admin: true,
          customerId: current.uid,
        );
        _listenToAdminCollections();
      } else {
        _signIn(
          name: current.displayName ?? 'Customer',
          email: current.email ?? '',
          phone: '',
          admin: false,
          customerId: current.uid,
        );
        _listenToUserCollections(current.uid);
      }
    }
  }

  void _listenToPublicCollections() {
    _productsSub = FirebaseService.streamProducts().listen((data) {
      _products
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _categoriesSub = FirebaseService.streamCategories().listen((data) {
      if (data.isNotEmpty) {
        _categories
          ..clear()
          ..addAll(data);
        notifyListeners();
      }
    }, onError: _handleStreamError);

    _bannersSub = FirebaseService.streamBanners().listen((data) {
      _banners
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _reviewsSub = FirebaseService.streamReviews().listen((data) {
      _reviews
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _settingsSub = FirebaseService.streamSettings().listen((data) {
      _shippingFee = (data['shippingFee'] as num? ?? 199).toDouble();
      _taxRate = (data['taxRate'] as num? ?? 0.05).toDouble();
      _currency = data['currency'] as String? ?? 'INR (₹)';
      _headlineRevenue = (data['headlineRevenue'] as num? ?? 0).toDouble();
      _headlineOrders = (data['headlineOrders'] as num? ?? 0).toInt();
      _headlineCustomers = (data['headlineCustomers'] as num? ?? 0).toInt();
      _headlineProducts = (data['headlineProducts'] as num? ?? 0).toInt();
      _headlinePending = (data['headlinePending'] as num? ?? 0).toInt();
      _headlineLowStock = (data['headlineLowStock'] as num? ?? 0).toInt();
      notifyListeners();
    }, onError: _handleStreamError);
  }

  void _listenToAdminCollections() {
    _cancelAdminSubs();
    _cancelUserSubs();

    _ordersSub?.cancel();
    _ordersSub = FirebaseService.streamAllOrders().listen((data) {
      _orders
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _customersSub = FirebaseService.streamCustomers().listen((data) {
      _customers
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _couponsSub = FirebaseService.streamCoupons().listen((data) {
      _coupons
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    _paymentsSub = FirebaseService.streamPayments().listen((data) {
      _payments
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);
  }

  void _cancelAdminSubs() {
    _customersSub?.cancel();
    _couponsSub?.cancel();
    _paymentsSub?.cancel();
  }

  void _listenToUserCollections(String uid) {
    _cancelUserSubs();
    _cancelAdminSubs();

    // Stream user orders from Firestore
    _ordersSub?.cancel();
    _ordersSub = FirebaseService.streamCustomerOrders(uid).listen((data) {
      _orders
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: _handleStreamError);

    // Stream coupons for user
    _couponsSub?.cancel();
    _couponsSub = FirebaseService.streamCoupons().listen((data) {
      _coupons
        ..clear()
        ..addAll(data);
      notifyListeners();
    }, onError: (_) {});

    _cartSub = FirebaseService.streamCart(uid).listen((data) {
      _cart
        ..clear()
        ..addAll(data);
      notifyListeners();
    });

    _addressesSub = FirebaseService.streamAddresses(uid).listen((data) {
      _addresses
        ..clear()
        ..addAll(data);
      if (_selectedAddressId == null && _addresses.isNotEmpty) {
        _selectedAddressId = _addresses.where((a) => a.isDefault).firstOrNull?.id ?? _addresses.first.id;
      }
      notifyListeners();
    });

    _wishlistSub = FirebaseService.streamWishlist(uid).listen((data) {
      _wishlist
        ..clear()
        ..addAll(data);
      notifyListeners();
    });
  }

  void _cancelUserSubs() {
    _cartSub?.cancel();
    _addressesSub?.cancel();
    _wishlistSub?.cancel();
  }

  void _handleStreamError(Object error) {
    _error = error.toString();
    notifyListeners();
  }

  // ─── Categories ────────────────────────────────────────────────────────────

  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final id = trimmed.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
    final cat = StoreCategory(
      id: id,
      name: trimmed,
      icon: Icons.checkroom_outlined,
      onGrid: true,
      onHome: true,
      order: _categories.length + 1,
    );
    final exists = _categories.indexWhere((c) => c.id == id);
    if (exists >= 0) {
      _categories[exists] = cat;
    } else {
      _categories.add(cat);
    }
    notifyListeners();
    try {
      await FirebaseService.addCategory(cat);
    } catch (e) {
      debugPrint('Firestore addCategory error: $e');
    }
  }

  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
    try {
      await FirebaseService.deleteCategory(id);
    } catch (e) {
      debugPrint('Firestore deleteCategory error: $e');
    }
  }

  // ─── Product look-ups ──────────────────────────────────────────────────────

  Product? productById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  ShopOrder? orderById(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Customer? customerById(String id) {
    for (final c in _customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  Address? get selectedAddress {
    for (final a in _addresses) {
      if (a.id == _selectedAddressId) return a;
    }
    return _addresses.where((a) => a.isDefault).firstOrNull ??
        (_addresses.isEmpty ? null : _addresses.first);
  }

  List<Product> productsForCategory(String categoryId) {
    final norm = categoryId.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
    final singular = norm.endsWith('s') && norm.length > 3
        ? norm.substring(0, norm.length - 1)
        : norm;
    if (norm == 'new') return _products.where((p) => p.isNew).toList();
    if (norm == 'winter') {
      return _products
          .where((p) =>
              p.category.toLowerCase() == 'winter' ||
              p.category.toLowerCase() == 'hoodies' ||
              p.category.toLowerCase() == 'jackets')
          .toList();
    }
    return _products.where((p) {
      final catNorm = p.category.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
      final catSingular = catNorm.endsWith('s') && catNorm.length > 3
          ? catNorm.substring(0, catNorm.length - 1)
          : catNorm;
      return catNorm == norm ||
          catSingular == singular ||
          catNorm.contains(singular) ||
          norm.contains(catSingular);
    }).toList();
  }

  int countForCategory(String categoryId) =>
      productsForCategory(categoryId).length;

  List<Product> get wishlistProducts =>
      _wishlist.map(productById).whereType<Product>().toList(growable: false);

  List<Product> get newArrivals {
    final list = _products.where((p) => p.isNew).toList();
    if (list.isNotEmpty) return list;
    return _products.take(6).toList();
  }

  List<Product> get bestSellers {
    if (_products.isEmpty) return const [];
    final salesCount = <String, int>{};
    for (final order in _orders) {
      if (order.status != OrderStatus.cancelled) {
        for (final line in order.lines) {
          salesCount[line.productId] =
              (salesCount[line.productId] ?? 0) + line.quantity;
        }
      }
    }
    final ranked = [..._products]..sort((a, b) {
        final aCount = (salesCount[a.id] ?? 0) > 0 ? (salesCount[a.id] ?? 0) : a.weeklySales;
        final bCount = (salesCount[b.id] ?? 0) > 0 ? (salesCount[b.id] ?? 0) : b.weeklySales;
        return bCount.compareTo(aCount);
      });
    return ranked.take(5).toList();
  }

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  List<ShopOrder> ordersForCustomer(String customerId) =>
      _orders.where((o) => o.customerId == customerId).toList(growable: false);

  List<ShopOrder> get myOrders {
    if (_customerId == null) return const [];
    // The Firestore stream for customers already filters by UID.
    // This getter is therefore an identity pass-through for the user's orders list.
    return _orders.where((o) => o.customerId == _customerId).toList(growable: false);
  }

  int get activeOrderCount => myOrders
      .where((o) =>
          o.status != OrderStatus.delivered &&
          o.status != OrderStatus.cancelled)
      .length;

  // ─── Cart Calculations ─────────────────────────────────────────────────────

  double get cartSubtotal {
    var sum = 0.0;
    for (final item in _cart) {
      final p = productById(item.productId);
      if (p != null) sum += p.price * item.quantity;
    }
    return sum;
  }

  Coupon? get appliedCoupon {
    final code = _appliedCoupon;
    if (code == null) return null;
    for (final c in _coupons) {
      if (c.code.toLowerCase() == code.toLowerCase()) return c;
    }
    return null;
  }

  double get discountAmount {
    final c = appliedCoupon;
    if (c == null || !c.active || cartSubtotal < c.minOrder) return 0;
    return cartSubtotal * c.percent / 100;
  }

  double get cartShipping {
    final c = appliedCoupon;
    if (c != null && c.freeShipping && cartSubtotal >= c.minOrder) return 0;
    return _cart.isEmpty ? 0 : _shippingFee;
  }

  double get cartTax =>
      ((cartSubtotal - discountAmount) * _taxRate).floorToDouble();

  double get cartTotal =>
      (cartSubtotal - discountAmount) + cartShipping + cartTax;

  // ─── Auth ──────────────────────────────────────────────────────────────────

  /// Sign in with email & password via Firebase Auth.
  /// Returns null on success, or an error message string.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim().toLowerCase();
    if (trimmed.isEmpty || password.isEmpty) {
      return 'Enter your email and password.';
    }

    if (trimmed == AppText.demoAdminEmail.toLowerCase()) {
      return await loginAsAdmin(password: password);
    }

    _setLoading(true);
    try {
      UserCredential cred;
      try {
        cred = await AuthService.signIn(trimmed, password);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          try {
            cred = await AuthService.signUp(
              trimmed,
              password,
              displayName: 'Customer',
            );
          } catch (_) {
            return AuthService.friendlyError(e);
          }
        } else {
          return AuthService.friendlyError(e);
        }
      }
      final uid = cred.user!.uid;
      final customer = await FirebaseService.fetchCustomer(uid);
      _signIn(
        name: cred.user?.displayName ?? customer?.name ?? 'Customer',
        email: trimmed,
        phone: customer?.phone ?? '',
        admin: false,
        customerId: uid,
      );
      _listenToUserCollections(uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } catch (e) {
      return 'Sign-in failed. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> loginAsAdmin({String? password}) async {
    _setLoading(true);
    try {
      final pass = password ?? AppText.demoAdminPassword;
      UserCredential cred;
      try {
        cred = await AuthService.signIn(AppText.demoAdminEmail, pass);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          cred = await AuthService.signUp(
            AppText.demoAdminEmail,
            pass,
            displayName: 'Admin User',
          );
        } else {
          return AuthService.friendlyError(e);
        }
      }

      final uid = cred.user?.uid;
      if (uid == null) {
        return 'Admin sign-in failed. Please try again.';
      }
      _signIn(
        name: 'Admin',
        email: AppText.demoAdminEmail,
        phone: '',
        admin: true,
        customerId: uid,
      );
      _listenToAdminCollections();
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } catch (_) {
      return 'Admin sign-in failed. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  /// Register a new customer with Firebase Auth + create Firestore record.
  /// Returns null on success, or an error message string.
  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirm,
  }) async {
    final nameError = AppValidators.name(name);
    if (nameError != null) return nameError;
    final emailError = AppValidators.email(email);
    if (emailError != null) return emailError;
    final phoneError = AppValidators.phone(phone);
    if (phoneError != null) return phoneError;
    final passwordError = AppValidators.password(password);
    if (passwordError != null) return passwordError;
    if (password != confirm) return 'Passwords do not match.';

    _setLoading(true);
    try {
      final cred = await AuthService.signUp(
        email.trim(),
        password,
        displayName: name.trim(),
      );
      final uid = cred.user!.uid;
      final customer = Customer(
        id: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        joinedOn: DateTime.now(),
      );
      await FirebaseService.upsertCustomer(customer);
      _signIn(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        admin: false,
        customerId: uid,
      );
      _listenToUserCollections(uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } catch (e) {
      return 'Registration failed. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  void _signIn({
    required String name,
    required String email,
    required bool admin,
    required String? customerId,
    required String phone,
  }) {
    _sessionName = name;
    _sessionEmail = email;
    _sessionPhone = phone;
    _isAdmin = admin;
    _customerId = customerId;
    _tabIndex = 0;
    notifyListeners();
  }

  Future<void> logout() async {
    await AuthService.signOut();
    _sessionName = null;
    _sessionEmail = null;
    _sessionPhone = null;
    _isAdmin = false;
    _customerId = null;
    _appliedCoupon = null;
    _cart.clear();
    _addresses.clear();
    _wishlist.clear();
    _orders.clear();
    _customers.clear();
    _payments.clear();
    _cancelUserSubs();
    _cancelAdminSubs();
    notifyListeners();
  }

  // ─── Password ──────────────────────────────────────────────────────────────

  Future<String?> changePassword({
    required String current,
    required String next,
    required String confirm,
  }) async {
    final passwordError = AppValidators.password(next);
    if (passwordError != null) return passwordError;
    if (next != confirm) return 'New passwords do not match.';
    _setLoading(true);
    try {
      await AuthService.changePassword(current, next);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> resetPassword({required String email}) async {
    final emailError = AppValidators.email(email);
    if (emailError != null) return emailError;
    _setLoading(true);
    try {
      await AuthService.resetPassword(email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } finally {
      _setLoading(false);
    }
  }

  // ─── Search ────────────────────────────────────────────────────────────────

  void rememberSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.remove(trimmed);
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 8) _recentSearches.removeLast();
    notifyListeners();
  }

  void clearSearches() {
    _recentSearches.clear();
    notifyListeners();
  }

  List<Product> search(String query) {
    final raw = query.trim().toLowerCase();
    if (raw.isEmpty) return _products;
    final needle = raw.replaceAll('-', '').replaceAll(' ', '');
    final singular = needle.endsWith('s') && needle.length > 3
        ? needle.substring(0, needle.length - 1)
        : needle;

    return _products.where((p) {
      final pName = p.name.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
      final pCat = p.category.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
      final pDesc = p.description.toLowerCase().replaceAll('-', '').replaceAll(' ', '');
      final pSub = p.subtitle.toLowerCase().replaceAll('-', '').replaceAll(' ', '');

      final isTeeSearch = needle.contains('tshirt') || needle.contains('tee');
      final isTeeProduct = pCat == 'tshirts' || pName.contains('tee') || pName.contains('tshirt');

      final isWinterSearch = needle.contains('winter');
      final isWinterProduct = pCat == 'winter' || pCat == 'hoodies' || pCat == 'jackets';

      return pName.contains(needle) ||
          pName.contains(singular) ||
          pCat.contains(needle) ||
          pCat.contains(singular) ||
          pDesc.contains(needle) ||
          pSub.contains(needle) ||
          (isTeeSearch && isTeeProduct) ||
          (isWinterSearch && isWinterProduct);
    }).toList();
  }

  // ─── Wishlist ──────────────────────────────────────────────────────────────

  bool isWished(String productId) => _wishlist.contains(productId);

  Future<void> toggleWishlist(String productId) async {
    final uid = _customerId;
    if (uid == null) return;
    if (_wishlist.contains(productId)) {
      await FirebaseService.removeFromWishlist(uid, productId);
    } else {
      await FirebaseService.addToWishlist(uid, productId);
    }
    // Firestore stream will update _wishlist and call notifyListeners.
  }

  // ─── Cart ──────────────────────────────────────────────────────────────────

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    final uid = _customerId;
    if (uid == null) return;
    final existing = _cart.firstWhere(
      (i) => i.productId == productId,
      orElse: () => const CartItem(productId: '', quantity: 0),
    );
    final newQty =
        (existing.productId.isEmpty ? 0 : existing.quantity) + quantity;
    await FirebaseService.setCartItem(
      uid,
      CartItem(productId: productId, quantity: newQty),
    );
  }

  Future<void> setQuantity(String productId, int quantity) async {
    final uid = _customerId;
    if (uid == null) return;
    if (quantity <= 0) {
      await FirebaseService.removeCartItem(uid, productId);
    } else {
      await FirebaseService.setCartItem(
        uid,
        CartItem(productId: productId, quantity: quantity),
      );
    }
  }

  Future<void> removeFromCart(String productId) async {
    final uid = _customerId;
    if (uid == null) return;
    await FirebaseService.removeCartItem(uid, productId);
  }

  // ─── Coupons ───────────────────────────────────────────────────────────────

  String? applyCoupon(String code) {
    final formatError = AppValidators.promo(code);
    if (formatError != null) return formatError;
    final match = _coupons.where(
      (c) => c.code.toLowerCase() == code.trim().toLowerCase(),
    );
    if (match.isEmpty) return 'That promo code is not recognised.';
    final coupon = match.first;
    if (!coupon.active) return 'This coupon is turned off.';
    if (DateTime.now().isAfter(coupon.validTill)) {
      return 'This coupon has expired.';
    }
    if (cartSubtotal < coupon.minOrder) {
      return 'Add more to the cart to use ${coupon.code}.';
    }
    _appliedCoupon = coupon.code;
    notifyListeners();
    return null;
  }

  // ─── Address ───────────────────────────────────────────────────────────────

  void selectAddress(String id) {
    _selectedAddressId = id;
    notifyListeners();
  }

  Future<void> addAddress({
    required String label,
    required String name,
    required String lines,
    required String phone,
    bool isDefault = false,
  }) async {
    final uid = _customerId;
    if (uid == null) return;
    final address = Address(
      id: 'addr${DateTime.now().millisecondsSinceEpoch}',
      label: label,
      name: name,
      lines: lines,
      phone: phone,
      isDefault: isDefault || _addresses.isEmpty,
    );
    _addresses.add(address);
    _selectedAddressId = address.id;
    notifyListeners();
    await FirebaseService.upsertAddress(uid, address);
  }

  Future<void> deleteAddress(String id) async {
    final uid = _customerId;
    if (uid == null) return;
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddressId == id) {
      _selectedAddressId = _addresses.isNotEmpty ? _addresses.first.id : null;
    }
    notifyListeners();
    try {
      await FirebaseService.deleteAddress(uid, id);
    } catch (e) {
      debugPrint('Firestore deleteAddress error: $e');
    }
  }

  // ─── Payment ───────────────────────────────────────────────────────────────

  void selectPayment(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  // ─── Place Order ───────────────────────────────────────────────────────────

  Future<String?> placeOrder() async {
    if (_cart.isEmpty) return 'Your cart is empty.';
    final address = selectedAddress;
    if (address == null) return 'Choose a shipping address.';

    final lines = <OrderLine>[];
    for (final item in _cart) {
      final product = productById(item.productId);
      if (product == null) continue;
      if (product.stock < item.quantity) {
        return '${product.name} only has ${product.stock} left.';
      }
      lines.add(OrderLine(
        productId: product.id,
        name: product.name,
        image: product.image,
        price: product.price,
        quantity: item.quantity,
      ));
    }

    final order = ShopOrder(
      id: '', // Firestore will auto-assign
      customerId: _customerId ?? 'guest',
      customerName: sessionName,
      placedAt: DateTime.now(),
      status: OrderStatus.pending,
      lines: lines,
      shipping: cartShipping,
      tax: cartTax,
      paymentMethod: _paymentMethod,
      paymentStatus: 'Paid',
      address: '${address.name}\n${address.lines}',
      timeline: {OrderStatus.pending: DateTime.now()},
    );

    _setLoading(true);
    try {
      final orderId = await FirebaseService.placeOrder(order);
      _lastOrderId = orderId;

      // Save payment record
      await FirebaseService.addPaymentRecord(PaymentRecord(
        id: 'PAY$orderId',
        customerName: sessionName,
        date: DateTime.now(),
        amount: order.total,
        status: 'Success',
      ));

      // Clear cart
      if (_customerId != null) {
        await FirebaseService.clearCart(_customerId!);
      }

      _appliedCoupon = null;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Could not place order. Please try again.';
    } finally {
      _setLoading(false);
    }
  }

  // ─── Admin: Products ───────────────────────────────────────────────────────

  Future<void> saveProduct({
    String? id,
    required String name,
    required String category,
    required double price,
    required double discount,
    required int stock,
    required String description,
    required String image,
    bool? isNew,
  }) async {
    final compare = discount > 0 ? price + discount : null;
    final p = Product(
      id: id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: category,
      price: price,
      compareAtPrice: compare,
      stock: stock,
      image: image,
      description: description,
      isNew: isNew ?? (id == null),
      subtitle: description,
    );
    _setLoading(true);
    try {
      if (id == null) {
        await FirebaseService.addProduct(p);
      } else {
        await FirebaseService.updateProduct(id, p);
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
    try {
      await FirebaseService.deleteProduct(id);
    } catch (e) {
      debugPrint('Firestore deleteProduct error: $e');
    }
  }

  // ─── Admin: Orders ─────────────────────────────────────────────────────────

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await FirebaseService.updateOrderStatus(orderId, status);
    // Firestore stream will sync the updated list.
  }

  // ─── Admin: Reviews ────────────────────────────────────────────────────────

  Future<void> setReviewStatus(String reviewId, ReviewStatus status) async {
    await FirebaseService.updateReviewStatus(reviewId, status);
  }

  // ─── Admin: Coupons ────────────────────────────────────────────────────────

  void toggleCoupon(String code, bool active) {
    final index = _coupons.indexWhere((coupon) => coupon.code == code);
    if (index >= 0) {
      _coupons[index] = _coupons[index].copyWith(active: active);
      notifyListeners();
    }
    FirebaseService.updateCoupon(code, active: active);
  }

  void addCoupon({
    required String code,
    required int percent,
    required double minOrder,
    required DateTime validTill,
  }) {
    final coupon = Coupon(
      code: code.trim().toUpperCase(),
      percent: percent,
      minOrder: minOrder,
      validTill: validTill,
    );
    _coupons.insert(0, coupon);
    notifyListeners();
    FirebaseService.addCoupon(coupon);
  }

  Future<void> deleteCoupon(String code) async {
    await FirebaseService.deleteCoupon(code);
  }

  void toggleBanner(String id, bool active) {
    final index = _banners.indexWhere((banner) => banner.id == id);
    if (index >= 0) {
      _banners[index] = _banners[index].copyWith(active: active);
      notifyListeners();
      FirebaseService.upsertBanner(_banners[index]);
    }
  }

  // ─── Admin: Settings ───────────────────────────────────────────────────────

  Future<void> updateStoreSettings({
    double? shippingFee,
    double? taxRate,
    String? currency,
  }) async {
    final data = <String, dynamic>{};
    if (shippingFee != null) data['shippingFee'] = shippingFee;
    if (taxRate != null) data['taxRate'] = taxRate;
    if (currency != null) data['currency'] = currency;
    if (data.isEmpty) return;
    await FirebaseService.updateSettings(data);
  }

  // ─── UI helpers ────────────────────────────────────────────────────────────

  void setTab(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ─── Notifications (local only for now) ───────────────────────────────────

  void sendNotification({
    required String audience,
    required String title,
    required String message,
    required DateTime sendAt,
  }) {
    _notifications.insert(
      0,
      StoreNotification(
        id: 'n${DateTime.now().millisecondsSinceEpoch}',
        audience: audience,
        title: title,
        message: message,
        sendAt: sendAt,
      ),
    );
    notifyListeners();
  }

  // ─── Cleanup ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _productsSub?.cancel();
    _categoriesSub?.cancel();
    _ordersSub?.cancel();
    _customersSub?.cancel();
    _reviewsSub?.cancel();
    _couponsSub?.cancel();
    _bannersSub?.cancel();
    _paymentsSub?.cancel();
    _settingsSub?.cancel();
    _cancelUserSubs();
    _cancelAdminSubs();
    super.dispose();
  }
}
