import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/core/format.dart';
import 'package:textiles/models/order.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/screens/user/order_details_screen.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/bottom_nav.dart';
import 'package:textiles/widgets/product_card.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<StoreRepository>().myOrders;
    return Scaffold(
      appBar: const TextilesAppBar(
        title: 'My Orders',
        titleColor: AppColors.green,
        showBack: true,
      ),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 64, color: AppColors.muted),
                  const SizedBox(height: 14),
                  const Text(
                    'No orders placed yet.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Explore our collection and place your first order!',
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.popUntil(context, (r) => r.isFirst);
                      selectTab(context, 0);
                    },
                    child: const Text('Start Shopping'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = orders[index];
                final line = order.lines.first;
                final isCancelled = order.status == OrderStatus.cancelled;

                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => UserOrderDetailsScreen(orderId: order.id),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: AppStyles.card(),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 68,
                          height: 76,
                          child: CatalogImage(image: line.image, radius: 10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.name,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.lines.length} item${order.lines.length > 1 ? "s" : ""} · ${Format.inr(order.total)}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Order ID: ${order.id}',
                                style: const TextStyle(color: AppColors.muted, fontSize: 12),
                              ),
                              Text(
                                Format.date(order.placedAt),
                                style: const TextStyle(color: AppColors.muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isCancelled
                                    ? const Color(0xFFFFECEC)
                                    : (order.status == OrderStatus.delivered
                                        ? AppColors.greenSoft
                                        : const Color(0xFFE8F1FF)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isCancelled ? 'Cancelled' : order.status.label,
                                style: TextStyle(
                                  color: isCancelled
                                      ? AppColors.danger
                                      : (order.status == OrderStatus.delivered
                                          ? AppColors.greenDark
                                          : const Color(0xFF1976D2)),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Icon(Icons.chevron_right, color: AppColors.muted),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: const AppBottomNav(index: 3),
    );
  }
}
