import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:textiles/models/coupon.dart';
import 'package:textiles/models/customer.dart';
import 'package:textiles/models/order.dart';
import 'package:textiles/models/payment_record.dart';
import 'package:textiles/models/product.dart';
import 'package:textiles/models/review.dart';
import 'package:textiles/resources/app_images.dart';
import 'package:textiles/resources/app_text.dart';

/// Populates Firestore with the initial seed data on first launch.
///
/// Checks for a `seeded` flag in the `settings/store` document so it
/// only runs once, even if the app is restarted.
class SeedService {
  static final _db = FirebaseFirestore.instance;

  /// Call this at startup. Idempotent â€” safe to call every time the app opens.
  static Future<void> seedIfNeeded() async {
    final settingsRef = _db.collection('settings').doc('store');
    final settingsSnap = await settingsRef.get();

    if (settingsSnap.exists && (settingsSnap.data()?['seeded'] == true)) {
      return; // Already seeded
    }

    await Future.wait([
      _seedSettings(settingsRef),
      _seedCategories(),
      _seedProducts(),
      _seedCoupons(),
      _seedBanners(),
      _seedCustomers(),
      _seedOrders(),
      _seedReviews(),
      _seedPayments(),
    ]);

    // Mark as seeded
    await settingsRef.set({'seeded': true}, SetOptions(merge: true));
  }

  // â”€â”€â”€ Settings â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedSettings(DocumentReference ref) async {
    await ref.set({
      'shippingFee': 199.0,
      'taxRate': 0.05,
      'currency': 'INR (â‚¹)',
      'headlineRevenue': 245890.0,
      'headlineOrders': 1248,
      'headlineCustomers': 2356,
      'headlineProducts': 356,
      'headlinePending': 84,
    }, SetOptions(merge: true));
  }

  // â”€â”€â”€ Categories â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedCategories() async {
    final batch = _db.batch();
    final cats = [
      {'id': 'tshirts', 'name': 'T-Shirts', 'blurb': 'Casual everyday tees', 'onHome': true, 'onGrid': true, 'order': 1},
      {'id': 'shirts', 'name': 'Shirts', 'blurb': 'Smart formal & casual shirts', 'onHome': true, 'onGrid': true, 'order': 2},
      {'id': 'jeans', 'name': 'Jeans', 'blurb': 'Denim for every occasion', 'onHome': true, 'onGrid': false, 'order': 3},
      {'id': 'pants', 'name': 'Pants', 'blurb': 'Trousers & chinos', 'onHome': false, 'onGrid': true, 'order': 4},
      {'id': 'shorts', 'name': 'Shorts', 'blurb': 'Cool summer shorts', 'onHome': false, 'onGrid': true, 'order': 5},
      {'id': 'winter', 'name': 'Winter', 'blurb': 'Stay warm in style', 'onHome': false, 'onGrid': true, 'order': 6},
      {'id': 'hoodies', 'name': 'Hoodies', 'blurb': 'Cosy hooded sweatshirts', 'onHome': false, 'onGrid': false, 'order': 7},
      {'id': 'jackets', 'name': 'Jackets', 'blurb': 'Stylish outerwear', 'onHome': false, 'onGrid': false, 'order': 8},
      {'id': 'blazers', 'name': 'Blazer', 'blurb': 'Sharp blazers', 'onHome': false, 'onGrid': false, 'order': 9},
      {'id': 'accessories', 'name': 'Accessories', 'blurb': 'Complete your look', 'onHome': false, 'onGrid': false, 'order': 10},
    ];
    for (final c in cats) {
      batch.set(_db.collection('categories').doc(c['id'] as String), c);
    }
    await batch.commit();
  }

  // â”€â”€â”€ Products â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedProducts() async {
    final products = [
      Product(id: 'p-monkey', name: 'Monkey Graphic Tee', category: 'tshirts', price: 899, stock: 45, image: AppImages.monkeyTee, description: 'Bold graphic tee with monkey print. Premium 100% cotton fabric.', compareAtPrice: 1299, isNew: true, weeklySales: 23, subtitle: 'Bold graphic print'),
      Product(id: 'p-scribble', name: 'Scribble Art Hoodie', category: 'hoodies', price: 1599, stock: 28, image: AppImages.scribbleHoodie, description: 'Warm scribble-art hoodie with fleece lining.', compareAtPrice: 2199, weeklySales: 15, subtitle: 'Fleece lined'),
      Product(id: 'p-gray-trousers', name: 'Gray Slim Trousers', category: 'pants', price: 1299, stock: 18, image: AppImages.grayTrousers, description: 'Classic slim-fit gray trousers for formal occasions.', weeklySales: 8, subtitle: 'Slim fit'),
      Product(id: 'p-flame', name: 'Flame Denim Jacket', category: 'jackets', price: 2499, stock: 12, image: AppImages.flameJacket, description: 'Statement denim jacket with flame embroidery.', compareAtPrice: 3499, isNew: true, weeklySales: 19, subtitle: 'Flame embroidery'),
      Product(id: 'p-polo-maroon', name: 'Maroon Polo Shirt', category: 'shirts', price: 799, stock: 65, image: AppImages.poloMaroon, description: 'Classic maroon polo shirt with ribbed collar.', weeklySales: 30, subtitle: 'Ribbed collar'),
      Product(id: 'p-abstract', name: 'Abstract Art Tee', category: 'tshirts', price: 999, stock: 32, image: AppImages.abstractTee, description: 'Eye-catching abstract art printed tee.', compareAtPrice: 1399, weeklySales: 12, subtitle: 'Abstract print'),
      Product(id: 'p-smoke', name: 'Smoke Effect Tee', category: 'tshirts', price: 849, stock: 40, image: AppImages.smokeTee, description: 'Mysterious smoke effect design on premium cotton.', weeklySales: 18, subtitle: 'Smoke effect'),
      Product(id: 'p-marble', name: 'Marble Print Tee', category: 'tshirts', price: 899, stock: 25, image: AppImages.marbleTee, description: 'Elegant marble texture print on soft cotton tee.', weeklySales: 10, subtitle: 'Marble texture'),
      Product(id: 'p-raglan', name: 'Raglan Baseball Tee', category: 'tshirts', price: 749, stock: 50, image: AppImages.raglan, description: 'Classic raglan baseball tee with contrast sleeves.', weeklySales: 22, subtitle: 'Contrast sleeves'),
      Product(id: 'p-varsity', name: 'Varsity Jacket', category: 'jackets', price: 3499, stock: 8, image: AppImages.varsity, description: 'Authentic varsity jacket with chenille patches.', compareAtPrice: 4999, isNew: true, weeklySales: 7, subtitle: 'Chenille patches'),
      Product(id: 'p-navy-hoodie', name: 'Navy Blue Hoodie', category: 'hoodies', price: 1399, stock: 35, image: AppImages.navyHoodie, description: 'Classic navy blue pullover hoodie.', weeklySales: 20, subtitle: 'Pullover style'),
      Product(id: 'p-green-hoodie', name: 'Forest Green Hoodie', category: 'hoodies', price: 1499, stock: 22, image: AppImages.greenHoodie, description: 'Rich forest green hoodie with kangaroo pocket.', weeklySales: 14, subtitle: 'Kangaroo pocket'),
      Product(id: 'p-lion-hoodie', name: 'Lion Print Hoodie', category: 'hoodies', price: 1699, stock: 15, image: AppImages.lionHoodie, description: 'Fierce lion graphic print hoodie.', compareAtPrice: 2299, isNew: true, weeklySales: 11, subtitle: 'Lion graphic'),
      Product(id: 'p-joggers', name: 'Slim Fit Joggers', category: 'pants', price: 999, stock: 42, image: AppImages.joggers, description: 'Comfortable slim fit joggers with elastic waist.', weeklySales: 25, subtitle: 'Elastic waist'),
      Product(id: 'p-stripe', name: 'Classic Stripe Shirt', category: 'shirts', price: 1299, stock: 38, image: AppImages.stripeShirt, description: 'Timeless classic stripe dress shirt.', weeklySales: 16, subtitle: 'Dress shirt'),
      Product(id: 'p-tan-plaid', name: 'Tan Plaid Shirt', category: 'shirts', price: 1199, stock: 28, image: AppImages.tanPlaid, description: 'Warm tan plaid flannel shirt.', weeklySales: 9, subtitle: 'Flannel fabric'),
      Product(id: 'p-red-plaid', name: 'Red Plaid Flannel Shirt', category: 'shirts', price: 1199, stock: 20, image: AppImages.redPlaid, description: 'Classic red plaid flannel shirt for cool days.', compareAtPrice: 1599, weeklySales: 13, subtitle: 'Classic plaid'),
      Product(id: 'p-green-plaid', name: 'Green Plaid Shirt', category: 'shirts', price: 1099, stock: 30, image: AppImages.greenPlaid, description: 'Fresh green plaid shirt for casual occasions.', weeklySales: 11, subtitle: 'Casual fit'),
      Product(id: 'p-grid-tee', name: 'Grid Pattern Tee', category: 'tshirts', price: 699, stock: 55, image: AppImages.gridTee, description: 'Subtle grid pattern on lightweight cotton tee.', weeklySales: 20, subtitle: 'Lightweight'),
      Product(id: 'p-botanical', name: 'Botanical Print Tee', category: 'tshirts', price: 799, stock: 48, image: AppImages.botanicalTee, description: 'Tropical botanical print on organic cotton.', isNew: true, weeklySales: 17, subtitle: 'Organic cotton'),
      Product(id: 'p-black-jeans', name: 'Black Slim Jeans', category: 'jeans', price: 1599, stock: 33, image: AppImages.blackJeans, description: 'Sharp black slim-fit denim jeans.', compareAtPrice: 1999, weeklySales: 28, subtitle: 'Slim fit denim'),
      Product(id: 'p-track-pants', name: 'Track Pants', category: 'pants', price: 899, stock: 60, image: AppImages.trackPants, description: 'Athletic track pants with side stripe detail.', weeklySales: 32, subtitle: 'Side stripe'),
      Product(id: 'p-doodle-shorts', name: 'Doodle Print Shorts', category: 'shorts', price: 649, stock: 44, image: AppImages.doodleShorts, description: 'Fun doodle print board shorts.', weeklySales: 15, subtitle: 'Board shorts'),
      Product(id: 'p-palm-shorts', name: 'Palm Tree Shorts', category: 'shorts', price: 749, stock: 38, image: AppImages.palmShorts, description: 'Vibrant palm tree print summer shorts.', compareAtPrice: 999, weeklySales: 21, subtitle: 'Summer shorts'),
      Product(id: 'p-abstract-sweat', name: 'Abstract Sweatshirt', category: 'winter', price: 1299, stock: 20, image: AppImages.abstractSweat, description: 'Abstract art sweatshirt for cooler days.', weeklySales: 9, subtitle: 'Crew neck'),
      Product(id: 'p-formal-trousers', name: 'Formal Trousers', category: 'pants', price: 1499, stock: 25, image: AppImages.formalTrousers, description: 'Tailored formal trousers for office wear.', weeklySales: 7, subtitle: 'Office wear'),
      Product(id: 'p-vest', name: 'Knit Vest', category: 'winter', price: 899, stock: 30, image: AppImages.vest, description: 'Warm knit vest for layering.', isNew: true, weeklySales: 6, subtitle: 'Layering piece'),
      Product(id: 'p-blue-polo', name: 'Sky Blue Polo', category: 'shirts', price: 849, stock: 70, image: AppImages.bluePolo, description: 'Classic sky blue polo shirt.', weeklySales: 35, subtitle: 'Classic polo'),
      Product(id: 'p-striped-polo', name: 'Striped Polo', category: 'shirts', price: 899, stock: 45, image: AppImages.stripedPolo, description: 'Smart striped polo for casual occasions.', weeklySales: 19, subtitle: 'Striped design'),
      Product(id: 'p-street-hoodie', name: 'Street Art Hoodie', category: 'hoodies', price: 1799, stock: 18, image: AppImages.streetHoodie, description: 'Urban street art graphic hoodie.', compareAtPrice: 2499, isNew: true, weeklySales: 13, subtitle: 'Street art'),
    ];

    final batch = _db.batch();
    for (final p in products) {
      batch.set(_db.collection('products').doc(p.id), {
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
      });
    }
    await batch.commit();
  }

  // â”€â”€â”€ Coupons â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedCoupons() async {
    final coupons = [
      Coupon(code: 'Welcome10', percent: 10, minOrder: 999, validTill: DateTime(2027, 12, 31)),
      Coupon(code: 'Summer20', percent: 20, minOrder: 1999, validTill: DateTime(2027, 12, 31)),
      Coupon(code: 'FREESHIP', percent: 10, minOrder: 2999, validTill: DateTime(2027, 12, 31), freeShipping: true),
    ];
    final batch = _db.batch();
    for (final c in coupons) {
      batch.set(_db.collection('coupons').doc(c.code), c.toJson());
    }
    await batch.commit();
  }

  // â”€â”€â”€ Banners â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedBanners() async {
    await _db.collection('banners').doc('hero').set({
      'id': 'hero',
      'eyebrow': 'ARTISAN WOVEN',
      'title': 'Mastering the\nCraft of Thread',
      'action': 'Shop Collection',
      'image': AppImages.lifestyle,
      'active': true,
    });
  }

  // â”€â”€â”€ Customers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedCustomers() async {
    final customers = [
      Customer(id: 'john', name: 'John Doe', email: AppText.demoShopEmail, phone: '9876543210', joinedOn: DateTime(2026, 1, 15)),
      Customer(id: 'jane', name: 'Jane Smith', email: 'jane@example.com', phone: '9876543211', joinedOn: DateTime(2026, 2, 20)),
      Customer(id: 'robert', name: 'Robert Brown', email: 'robert@example.com', phone: '9876543212', joinedOn: DateTime(2026, 3, 5)),
      Customer(id: 'mark', name: 'Mark Bug', email: 'mark@example.com', phone: '9876543213', joinedOn: DateTime(2026, 4, 10)),
    ];
    final batch = _db.batch();
    for (final c in customers) {
      batch.set(_db.collection('customers').doc(c.id), c.toJson());
    }
    await batch.commit();
  }

  // â”€â”€â”€ Orders â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedOrders() async {
    final orders = [
      ShopOrder(
        id: 'TX123456789',
        customerId: 'john',
        customerName: 'John Doe',
        placedAt: DateTime(2026, 5, 12, 10, 30),
        status: OrderStatus.pending,
        paymentMethod: 'UPI',
        paymentStatus: 'Paid',
        shipping: 0,
        tax: 0,
        address: '123, MG Road, Bangalore,\nKarnataka - 560001',
        lines: const [
          OrderLine(productId: 'p-monkey', name: 'T-Shirt', image: AppImages.monkeyTee, price: 899, quantity: 1),
          OrderLine(productId: 'p-flame', name: 'Jacket', image: AppImages.flameJacket, price: 1299, quantity: 1),
        ],
        timeline: {OrderStatus.pending: DateTime(2026, 5, 12, 10, 30)},
      ),
      ShopOrder(
        id: 'TX123456788',
        customerId: 'jane',
        customerName: 'Jane Smith',
        placedAt: DateTime(2026, 5, 11, 10, 49),
        status: OrderStatus.shipped,
        paymentMethod: 'Card',
        paymentStatus: 'Paid',
        shipping: 0,
        tax: 0,
        address: '12 Residency Road, Bengaluru',
        lines: const [OrderLine(productId: 'p-stripe', name: 'Shirts', image: AppImages.stripeShirt, price: 2100, quantity: 1)],
        timeline: {
          OrderStatus.pending: DateTime(2026, 5, 12, 10, 30),
          OrderStatus.confirmed: DateTime(2026, 5, 13, 10, 49),
          OrderStatus.packed: DateTime(2026, 5, 14, 11, 30),
          OrderStatus.shipped: DateTime(2026, 5, 15, 0, 49),
        },
      ),
      ShopOrder(
        id: 'TX123456707',
        customerId: 'robert',
        customerName: 'Robert Brown',
        placedAt: DateTime(2026, 5, 11),
        status: OrderStatus.delivered,
        paymentMethod: 'UPI',
        paymentStatus: 'Paid',
        shipping: 0,
        tax: 0,
        address: 'MG Road, Ahmedabad',
        lines: const [OrderLine(productId: 'p-monkey', name: 'T-Shirt', image: AppImages.monkeyTee, price: 899, quantity: 1)],
        timeline: {
          OrderStatus.pending: DateTime(2026, 5, 8, 10, 30),
          OrderStatus.delivered: DateTime(2026, 5, 11, 16, 0),
        },
      ),
    ];

    final batch = _db.batch();
    for (final o in orders) {
      final timelineMap = <String, String>{};
      for (final e in o.timeline.entries) {
        timelineMap[e.key.name] = e.value.toIso8601String();
      }
      batch.set(_db.collection('orders').doc(o.id), {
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
        'timeline': timelineMap,
      });
    }
    await batch.commit();
  }

  // â”€â”€â”€ Reviews â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedReviews() async {
    final reviews = [
      ProductReview(id: 'r1', productName: 'Monkey Graphic Tee', customerName: 'John Doe', date: DateTime(2026, 5, 12), stars: 5, comment: 'Great quality & perfect fit.', status: ReviewStatus.approved),
      ProductReview(id: 'r2', productName: 'Flame Denim Jacket', customerName: 'Jane Smith', date: DateTime(2026, 5, 11), stars: 4, comment: 'Very comfortable.', status: ReviewStatus.pending),
      ProductReview(id: 'r3', productName: 'Navy Blue Hoodie', customerName: 'Robert Brown', date: DateTime(2026, 5, 11), stars: 4, comment: 'Good but collar is slightly different.', status: ReviewStatus.rejected),
    ];
    final batch = _db.batch();
    for (final r in reviews) {
      batch.set(_db.collection('reviews').doc(r.id), r.toJson());
    }
    await batch.commit();
  }

  // â”€â”€â”€ Payments â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> _seedPayments() async {
    final payments = [
      PaymentRecord(id: 'PAY123456', customerName: 'John Doe', date: DateTime(2026, 5, 12), amount: 1299, status: 'Success'),
      PaymentRecord(id: 'TX123456788', customerName: 'Jane Smith', date: DateTime(2026, 5, 11), amount: 2100, status: 'Success'),
      PaymentRecord(id: 'TX123456707', customerName: 'Robert Brown', date: DateTime(2026, 5, 11), amount: 899, status: 'Refunded'),
    ];
    final batch = _db.batch();
    for (final p in payments) {
      batch.set(_db.collection('payments').doc(p.id), p.toJson());
    }
    await batch.commit();
  }
}
