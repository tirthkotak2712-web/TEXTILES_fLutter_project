import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/core/format.dart';
import 'package:textiles/models/order.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/common.dart';
import 'package:textiles/widgets/product_card.dart';

class UserOrderDetailsScreen extends StatelessWidget {
  const UserOrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  static const _steps = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.packed,
    OrderStatus.shipped,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreRepository>();
    final order = store.orderById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: const TextilesAppBar(title: 'Order Details', showBack: true),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final isCancelled = order.status == OrderStatus.cancelled;
    final currentIndex = isCancelled ? -1 : _steps.indexOf(order.status);

    return Scaffold(
      appBar: TextilesAppBar(
        title: 'Order #${order.id}',
        titleColor: AppColors.green,
        showBack: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Order Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCancelled
                            ? const Color(0xFFFFECEC)
                            : (order.status == OrderStatus.delivered
                                ? AppColors.greenSoft
                                : const Color(0xFFE8F1FF)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order.status == OrderStatus.cancelled
                            ? 'Cancelled'
                            : order.status.label,
                        style: TextStyle(
                          color: isCancelled
                              ? AppColors.danger
                              : (order.status == OrderStatus.delivered
                                  ? AppColors.greenDark
                                  : const Color(0xFF1976D2)),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Placed on ${Format.dateTime(order.placedAt)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                Text(
                  'Payment: ${order.paymentMethod} (${order.paymentStatus})',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Order Tracking Timeline
          const Text(
            'Order Status Tracking',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppStyles.card(),
            child: isCancelled
                ? const Row(
                    children: [
                      Icon(Icons.cancel, color: AppColors.danger, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This order has been cancelled.',
                          style: TextStyle(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      for (var index = 0; index < _steps.length; index++)
                        _timelineStep(
                          label: _steps[index].label,
                          time: order.timeline[_steps[index]],
                          reached: currentIndex >= 0 && index <= currentIndex,
                          isLast: index == _steps.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),

          // Items
          Text(
            'Items (${order.lines.length})',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (final line in order.lines)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: AppStyles.card(),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CatalogImage(image: line.image, radius: 8),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Qty: ${line.quantity} × ${Format.inr(line.price)}',
                          style: const TextStyle(color: AppColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Format.inr(line.lineTotal),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // Shipping Address
          const Text(
            'Delivery Address',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppStyles.card(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, color: AppColors.green, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    order.address,
                    style: const TextStyle(fontSize: 14, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Price Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _summaryRow('Subtotal', Format.inr(order.subtotal)),
                _summaryRow('Shipping', Format.inr(order.shipping)),
                _summaryRow('Tax', Format.inr(order.tax)),
                const Divider(height: 20),
                _summaryRow('Total Paid', Format.inr(order.total), isBold: true),
              ],
            ),
          ),

          // Cancel Order Button (if eligible)
          if (!isCancelled &&
              order.status != OrderStatus.shipped &&
              order.status != OrderStatus.delivered) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel Order', style: TextStyle(fontWeight: FontWeight.w800)),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Cancel this order?'),
                    content: const Text('Are you sure you want to cancel this order?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Yes, Cancel'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await store.updateOrderStatus(order.id, OrderStatus.cancelled);
                  if (context.mounted) showAppMessage(context, 'Order cancelled.');
                }
              },
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _timelineStep({
    required String label,
    required DateTime? time,
    required bool reached,
    required bool isLast,
  }) {
    final color = reached ? AppColors.green : const Color(0xFFD0D0D0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                color: reached ? AppColors.green : Colors.white,
              ),
              child: reached
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            if (!isLast) Container(width: 2, height: 38, color: color),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: reached ? AppColors.ink : AppColors.muted,
                ),
              ),
              if (time != null)
                Text(
                  Format.dateTime(time),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              fontSize: isBold ? 17 : 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              fontSize: isBold ? 17 : 14,
              color: isBold ? AppColors.green : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
