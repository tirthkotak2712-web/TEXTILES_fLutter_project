import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/core/format.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/screens/admin/admin_drawer.dart';
import 'package:textiles/screens/admin/admin_nav.dart';
import 'package:textiles/screens/admin/admin_pages.dart';
import 'package:textiles/widgets/product_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreRepository>();
    final sellers = store.bestSellers;
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(
        title: const Text('Admin DashBoard', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => openAdminPage(context, const AdminNotificationsScreen()),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE6E6E6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.ink),
                  const SizedBox(width: 8),
                  Text('Today: ${Format.date(DateTime.now())}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              _stat(context, 'Total Revenue', Format.inr(store.totalRevenue), const AdminReportsScreen()),
              _stat(context, 'Total Order', Format.inr(store.totalOrdersCount, symbol: false), const AdminOrdersScreen()),
              _stat(context, 'Total Customers', Format.inr(store.totalCustomersCount, symbol: false), const AdminCustomersScreen()),
              _stat(context, 'Products', Format.inr(store.totalProductsCount, symbol: false), const AdminProductsScreen()),
              _stat(context, 'Pending Orders', '${store.pendingOrdersCount}', const AdminOrdersScreen(initialFilter: 'Pending')),
              _stat(context, 'Low Stock Items', '${store.lowStockProductsCount}', const AdminInventoryScreen(lowOnly: true)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppStyles.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Best Sellers', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 12),
                if (sellers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: Text('No products available.', style: TextStyle(color: AppColors.muted))),
                  )
                else
                  for (final product in sellers.take(3))
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 56, height: 56, child: CatalogImage(image: product.image, radius: 6)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                Text(Format.inr(product.price), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${store.salesCountFor(product)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                              const Text('SALES THIS\nWEEK', textAlign: TextAlign.right, style: TextStyle(fontSize: 9, color: AppColors.muted, fontWeight: FontWeight.w700, height: 1.15)),
                            ],
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value, Widget page) {
    return InkWell(
      onTap: () => openAdminPage(context, page),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppStyles.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const Spacer(),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
