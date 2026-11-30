import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:textiles/models/category.dart';
import 'package:textiles/models/coupon.dart';
import 'package:textiles/models/customer.dart';
import 'package:textiles/models/order.dart';
import 'package:textiles/models/payment_record.dart';
import 'package:textiles/models/product.dart';
import 'package:textiles/models/review.dart';
import 'package:textiles/models/store_banner.dart';
import 'package:textiles/resources/app_images.dart';
import 'package:textiles/resources/app_text.dart';

/// Populates Firestore with the initial seed data on first launch
/// and provides synchronous in-memory initial fallback data.
class SeedService {
  static final _db = FirebaseFirestore.instance;

  // ─── Initial In-Memory Fallback Data (Matches Original Screenshots) ──────

  static List<StoreCategory> get initialCategories => [
        StoreCategory.fromFirestore(id: 'tshirts', name: 'T-Shirts', blurb: 'Casual everyday tees', onHome: true, onGrid: true, order: 1),
        StoreCategory.fromFirestore(id: 'shirts', name: 'Shirt', blurb: 'Smart formal & casual shirts', onHome: true, onGrid: true, order: 2),
        StoreCategory.fromFirestore(id: 'pants', name: 'Pants', blurb: 'Trousers & chinos', onHome: false, onGrid: true, order: 3),
        StoreCategory.fromFirestore(id: 'shorts', name: 'Short', blurb: 'Cool summer shorts', onHome: false, onGrid: true, order: 4),
        StoreCategory.fromFirestore(id: 'winter', name: 'Winter', blurb: 'Stay warm in style', onHome: false, onGrid: true, order: 5),
        StoreCategory.fromFirestore(id: 'jeans', name: 'Jeans', blurb: 'Denim for every occasion', onHome: true, onGrid: false, order: 6),
        StoreCategory.fromFirestore(id: 'hoodies', name: 'Hoodies', blurb: 'Cosy hooded sweatshirts', onHome: false, onGrid: false, order: 7),
        StoreCategory.fromFirestore(id: 'jackets', name: 'Jackets', blurb: 'Stylish outerwear', onHome: false, onGrid: false, order: 8),
        StoreCategory.fromFirestore(id: 'blazers', name: 'Blazer', blurb: 'Sharp blazers', onHome: false, onGrid: false, order: 9),
        StoreCategory.fromFirestore(id: 'accessories', name: 'Accessories', blurb: 'Complete your look', onHome: false, onGrid: false, order: 10),
      ];

  static List<Product> get initialProducts => [
        Product(id: 'p-tshirt-4999', name: 'T-Shirt', category: 'tshirts', price: 4999, stock: 120, image: AppImages.monkeyTee, description: 'Premium designer T-shirt crafted from breathable long-staple cotton.', weeklySales: 154, subtitle: 'Premium 100% Cotton'),
        Product(id: 'p-hoodie-6999', name: 'Hoddie', category: 'hoodies', price: 6999, stock: 85, image: AppImages.streetHoodie, description: 'Heavyweight loopback French terry hoodie with kangaroo pocket.', weeklySales: 112, subtitle: 'Loopback French Terry'),
        Product(id: 'p-paints-7999', name: 'Paints', category: 'pants', price: 7999, stock: 70, image: AppImages.grayTrousers, description: 'Tailored regular-fit trousers cut with structured silhouette.', weeklySales: 89, subtitle: 'Tailored Structured Fit'),
        Product(id: 'p-suit-navy', name: 'Tailored Navy Suit', category: 'blazers', price: 4999, stock: 15, lowStockAt: 20, image: AppImages.formalTrousers, description: 'Two-piece navy suit in wool blend with peak lapel.', weeklySales: 124, subtitle: 'Wool-Blend Peak Lapel'),
        Product(id: 'p-shirt-oxford', name: 'Oxford White Shirt', category: 'shirts', price: 1499, stock: 48, image: AppImages.stripeShirt, description: 'Crisp button-down collar Oxford cotton shirt.', weeklySales: 98, subtitle: '100% Oxford Cotton'),
        Product(id: 'p-monkey', name: 'Monkey Graphic Tee', category: 'tshirts', price: 899, stock: 45, image: AppImages.monkeyTee, description: 'Bold graphic tee with monkey print. Premium 100% cotton fabric.', compareAtPrice: 1299, isNew: true, weeklySales: 23, subtitle: 'Bold graphic print'),
        Product(id: 'p-scribble', name: 'Scribble Art Hoodie', category: 'hoodies', price: 1599, stock: 28, image: AppImages.scribbleHoodie, description: 'Warm scribble-art hoodie with fleece lining.', compareAtPrice: 2199, weeklySales: 15, subtitle: 'Fleece lined'),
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
        Product(id: 'p-black-jeans', name: 'Black Slim Jeans', category: 'jeans', price: 1599, stock: 33, image: AppImages.blackJeans, description: 'Sharp black slim-fit denim jeans.', compareAtPrice: 1999, weeklySales: 28, subtitle: 'Slim fit denim'),
        Product(id: 'p-track-pants', name: 'Track Pants', category: 'pants', price: 899, stock: 60, image: AppImages.trackPants, description: 'Athletic track pants with side stripe detail.', weeklySales: 32, subtitle: 'Side stripe'),
        Product(id: 'p-palm-shorts', name: 'Palm Tree Shorts', category: 'shorts', price: 749, stock: 38, image: AppImages.palmShorts, description: 'Vibrant palm tree print summer shorts.', compareAtPrice: 999, weeklySales: 21, subtitle: 'Summer shorts'),
      ];

  static List<Coupon> get initialCoupons => [
        Coupon(code: 'Welcome10', percent: 10, minOrder: 999, validTill: DateTime(2027, 12, 31)),
        Coupon(code: 'Summer20', percent: 20, minOrder: 1999, validTill: DateTime(2027, 12, 31)),
        Coupon(code: 'FREESHIP', percent: 10, minOrder: 2999, validTill: DateTime(2027, 12, 31), freeShipping: true),
      ];

  static List<StoreBanner> get initialBanners => [
        const StoreBanner(
          id: 'hero',
          eyebrow: 'ARTISAN WOVEN',
          title: 'Mastering the\nCraft of Thread',
          action: 'Shop Collection',
          image: AppImages.lifestyle,
          active: true,
        ),
      ];

  static List<Customer> get initialCustomers => [
        Customer(id: 'c-john', name: 'John Doe', email: 'johndoe@gmail.com', phone: '+91 98765 43210', joinedOn: DateTime(2026, 1, 15)),
        Customer(id: 'c-jane', name: 'Jane Smith', email: 'janesmith@gmail.com', phone: '+91 98765 43211', joinedOn: DateTime(2026, 2, 20)),
        Customer(id: 'c-robert', name: 'Robert Brown', email: 'robertbrown@gmail.com', phone: '+91 98765 43212', joinedOn: DateTime(2026, 3, 5)),
        Customer(id: 'c-mark', name: 'Mark Bug', email: 'markbug@gmail.com', phone: '+91 98765 43213', joinedOn: DateTime(2026, 4, 18)),
        Customer(id: 'c-yash', name: 'Yash Patel', email: 'yashpatel@gmail.com', phone: '+91 98765 43214', joinedOn: DateTime(2026, 5, 2)),
        Customer(id: 'tirth', name: 'Tirth Kotak', email: AppText.demoShopEmail, phone: '+91 98765 43210', joinedOn: DateTime(2026, 1, 10)),
      ];

  static List<ShopOrder> get initialOrders => [
        ShopOrder(
          id: 'TX123456789',
          customerId: 'tirth',
          customerName: 'Tirth Kotak',
          placedAt: DateTime(2026, 5, 12, 10, 30),
          status: OrderStatus.pending,
          paymentMethod: 'UPI',
          paymentStatus: 'Paid',
          shipping: 0,
          tax: 0,
          address: '123, MG Road, Ahmedabad,\nGujarat - 380001',
          lines: const [
            OrderLine(productId: 'p-monkey', name: 'Monkey Graphic Tee', image: AppImages.monkeyTee, price: 899, quantity: 1),
            OrderLine(productId: 'p-flame', name: 'Flame Denim Jacket', image: AppImages.flameJacket, price: 1299, quantity: 1),
          ],
          timeline: {OrderStatus.pending: DateTime(2026, 5, 12, 10, 30)},
        ),
        ShopOrder(
          id: 'TX123456788',
          customerId: 'c-jane',
          customerName: 'Jane Smith',
          placedAt: DateTime(2026, 5, 11, 10, 49),
          status: OrderStatus.shipped,
          paymentMethod: 'Card',
          paymentStatus: 'Paid',
          shipping: 0,
          tax: 0,
          address: '45, Park Street, Kolkata,\nWest Bengal - 700016',
          lines: const [
            OrderLine(productId: 'p-stripe', name: 'Classic Stripe Shirt', image: AppImages.stripeShirt, price: 1299, quantity: 1),
          ],
          timeline: {
            OrderStatus.pending: DateTime(2026, 5, 12, 10, 30),
            OrderStatus.confirmed: DateTime(2026, 5, 13, 10, 49),
            OrderStatus.packed: DateTime(2026, 5, 14, 11, 30),
            OrderStatus.shipped: DateTime(2026, 5, 15, 0, 49),
          },
        ),
        ShopOrder(
          id: 'TX123456707',
          customerId: 'c-robert',
          customerName: 'Robert Brown',
          placedAt: DateTime(2026, 5, 8, 10, 30),
          status: OrderStatus.delivered,
          paymentMethod: 'UPI',
          paymentStatus: 'Paid',
          shipping: 0,
          tax: 0,
          address: '12, Brigade Road, Bangalore,\nKarnataka - 560001',
          lines: const [
            OrderLine(productId: 'p-polo-maroon', name: 'Maroon Polo Shirt', image: AppImages.poloMaroon, price: 799, quantity: 1),
          ],
          timeline: {
            OrderStatus.pending: DateTime(2026, 5, 8, 10, 30),
            OrderStatus.delivered: DateTime(2026, 5, 11, 16, 0),
          },
        ),
        ShopOrder(
          id: 'TX123456786',
          customerId: 'c-mark',
          customerName: 'Mark Bug',
          placedAt: DateTime(2026, 5, 5, 14, 20),
          status: OrderStatus.cancelled,
          paymentMethod: 'Net Banking',
          paymentStatus: 'Refunded',
          shipping: 0,
          tax: 0,
          address: '88, Connaught Place, New Delhi - 110001',
          lines: const [
            OrderLine(productId: 'p-scribble', name: 'Scribble Art Hoodie', image: AppImages.scribbleHoodie, price: 1599, quantity: 1),
          ],
          timeline: {
            OrderStatus.pending: DateTime(2026, 5, 5, 14, 20),
            OrderStatus.cancelled: DateTime(2026, 5, 5, 16, 45),
          },
        ),
      ];

  static List<ProductReview> get initialReviews => [
        ProductReview(id: 'r1', productName: 'T-Shirts', customerName: 'John Doe', date: DateTime(2026, 5, 12), stars: 5, comment: 'Great quality & perfect fit.', status: ReviewStatus.approved),
        ProductReview(id: 'r2', productName: 'Denim Jacket', customerName: 'Jane Smith', date: DateTime(2026, 5, 11), stars: 4, comment: 'Very comfortable and stylish.', status: ReviewStatus.pending),
        ProductReview(id: 'r3', productName: 'Hoddie', customerName: 'Robert Brown', date: DateTime(2026, 5, 10), stars: 3, comment: 'Good fabric but size runs slightly large.', status: ReviewStatus.rejected),
      ];

  static List<PaymentRecord> get initialPayments => [
        PaymentRecord(id: 'PAY123456', customerName: 'Tirth Kotak', date: DateTime(2026, 5, 12), amount: 2198, status: 'Success'),
        PaymentRecord(id: 'TX123456788', customerName: 'Jane Smith', date: DateTime(2026, 5, 11), amount: 1299, status: 'Success'),
        PaymentRecord(id: 'TX123456707', customerName: 'Robert Brown', date: DateTime(2026, 5, 8), amount: 799, status: 'Success'),
        PaymentRecord(id: 'TX123456786', customerName: 'Mark Bug', date: DateTime(2026, 5, 5), amount: 1599, status: 'Refunded'),
      ];

  // ─── Startup Seeding ───────────────────────────────────────────────────────

  /// Call this at startup. Idempotent — safe to call every time the app opens.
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

    await settingsRef.set({'seeded': true}, SetOptions(merge: true));
  }

  static Future<void> _seedSettings(DocumentReference ref) async {
    await ref.set({
      'shippingFee': 199.0,
      'taxRate': 0.05,
      'currency': 'INR (₹)',
      'headlineRevenue': 245890.0,
      'headlineOrders': 1248,
      'headlineCustomers': 2356,
      'headlineProducts': 356,
      'headlinePending': 84,
      'headlineLowStock': 23,
    }, SetOptions(merge: true));
  }

  static Future<void> _seedCategories() async {
    final batch = _db.batch();
    for (final c in initialCategories) {
      batch.set(_db.collection('categories').doc(c.id), {
        'id': c.id,
        'name': c.name,
        'blurb': c.blurb,
        'onHome': c.onHome,
        'onGrid': c.onGrid,
        'order': c.order,
      });
    }
    await batch.commit();
  }

  static Future<void> _seedProducts() async {
    final batch = _db.batch();
    for (final p in initialProducts) {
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

  static Future<void> _seedCoupons() async {
    final batch = _db.batch();
    for (final c in initialCoupons) {
      batch.set(_db.collection('coupons').doc(c.code), c.toJson());
    }
    await batch.commit();
  }

  static Future<void> _seedBanners() async {
    final batch = _db.batch();
    for (final b in initialBanners) {
      batch.set(_db.collection('banners').doc(b.id), b.toJson());
    }
    await batch.commit();
  }

  static Future<void> _seedCustomers() async {
    final batch = _db.batch();
    for (final c in initialCustomers) {
      batch.set(_db.collection('customers').doc(c.id), c.toJson());
    }

    batch.set(_db.collection('users').doc('tirth').collection('addresses').doc('addr-home'), {
      'id': 'addr-home',
      'label': 'Home',
      'name': 'Tirth Kotak',
      'lines': '123, MG Road, Ahmedabad,\nGujarat - 380001',
      'phone': '+91 98765 43210',
      'isDefault': true,
    });

    await batch.commit();
  }

  static Future<void> _seedOrders() async {
    final batch = _db.batch();
    for (final o in initialOrders) {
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

  static Future<void> _seedReviews() async {
    final batch = _db.batch();
    for (final r in initialReviews) {
      batch.set(_db.collection('reviews').doc(r.id), r.toJson());
    }
    await batch.commit();
  }

  static Future<void> _seedPayments() async {
    final batch = _db.batch();
    for (final p in initialPayments) {
      batch.set(_db.collection('payments').doc(p.id), p.toJson());
    }
    await batch.commit();
  }
}
