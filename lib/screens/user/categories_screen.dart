import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/screens/user/category_products_screen.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/bottom_nav.dart';
import 'package:textiles/widgets/product_card.dart';
import 'package:textiles/widgets/user_drawer.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allCats = context.watch<StoreRepository>().categories;
    final gridCats = allCats.where((category) => category.onGrid).toList();
    final categories = gridCats.isNotEmpty ? gridCats : allCats;
    return Scaffold(
      drawer: const UserDrawer(),
      appBar: const TextilesAppBar(
        title: 'Categories',
        titleColor: AppColors.green,
        showMenu: true,
        showCart: true,
      ),
      body: categories.isEmpty
          ? const Center(child: Text('No categories available.'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                return Material(
                  color: const Color(0xFFF4FAF6),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CategoryProductsScreen(categoryId: category.id),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: category.image != null
                                ? CatalogImage(
                                    image: category.image!,
                                    fit: BoxFit.contain,
                                    radius: 12,
                                  )
                                : Icon(category.icon,
                                    size: 56, color: AppColors.green),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            category.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            '${context.watch<StoreRepository>().countForCategory(category.id)} Items',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: const AppBottomNav(index: 1),
    );
  }
}
