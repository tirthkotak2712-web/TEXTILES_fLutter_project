import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/screens/user/payment_methods_screen.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/bottom_nav.dart';
import 'package:textiles/widgets/common.dart';

class ShippingAddressScreen extends StatelessWidget {
  const ShippingAddressScreen({super.key});

  void _showAddAddressDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: context.read<StoreRepository>().sessionName);
    final phoneCtrl = TextEditingController(text: context.read<StoreRepository>().sessionPhone);
    final labelCtrl = TextEditingController(text: 'Home');
    final linesCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Add Shipping Address',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Address Label', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: labelCtrl,
                    decoration: AppStyles.field(hint: 'Home, Office, Other'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a label.' : null,
                  ),
                  const SizedBox(height: 12),
                  const Text('Full Name', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: AppStyles.field(hint: 'Recipient full name'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter recipient name.' : null,
                  ),
                  const SizedBox(height: 12),
                  const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: linesCtrl,
                    maxLines: 2,
                    decoration: AppStyles.field(hint: 'Flat/House no, Street, Area, City, State - PIN'),
                    validator: (v) => (v == null || v.trim().length < 8) ? 'Enter a complete address.' : null,
                  ),
                  const SizedBox(height: 12),
                  const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: AppStyles.field(hint: 'e.g. +91 98765 43210'),
                    validator: (v) => (v == null || v.trim().length < 7) ? 'Enter a valid phone number.' : null,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Save Address',
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      await context.read<StoreRepository>().addAddress(
                            label: labelCtrl.text.trim(),
                            name: nameCtrl.text.trim(),
                            lines: linesCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                          );
                      if (sheetCtx.mounted) {
                        Navigator.pop(sheetCtx);
                        showAppMessage(context, 'Address added.');
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreRepository>();
    final addresses = store.addresses;
    return Scaffold(
      appBar: const TextilesAppBar(
        title: 'Shipping Address',
        titleColor: AppColors.green,
        showBack: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text(
                'Where should we deliver?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showAddAddressDialog(context),
                icon: const Icon(Icons.add, size: 18, color: AppColors.green),
                label: const Text(
                  'Add New',
                  style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (addresses.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  const Icon(Icons.location_on_outlined, size: 48, color: AppColors.muted),
                  const SizedBox(height: 10),
                  const Text(
                    'No shipping address found.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Please add a delivery address to proceed.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showAddAddressDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Shipping Address'),
                  ),
                ],
              ),
            )
          else
            for (final address in addresses)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => store.selectAddress(address.id),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppStyles.card(
                      selected: store.selectedAddressId == address.id,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          store.selectedAddressId == address.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: store.selectedAddressId == address.id
                              ? AppColors.green
                              : AppColors.muted,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${address.label} · ${address.name}',
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                                  if (address.isDefault) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.greenSoft,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'DEFAULT',
                                        style: TextStyle(fontSize: 10, color: AppColors.greenDark, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(address.lines),
                              const SizedBox(height: 2),
                              Text(address.phone, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.muted),
                          onPressed: () => store.deleteAddress(address.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Confirm Shipping Address',
            onPressed: () {
              if (store.selectedAddress == null) {
                showAppMessage(context, 'Please add and select a shipping address.');
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const PaymentMethodsScreen()),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(index: 2),
    );
  }
}
