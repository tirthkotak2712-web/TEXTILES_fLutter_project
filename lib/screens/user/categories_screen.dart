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
        title: 'Category',
        titleColor: AppColors.green,
        showMenu: true,
        showCart: true,
      ),
      body: categories.isEmpty
          ? const Center(child: Text('No categories available.'))
          : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isCardImage = category.image != null &&
                    category.image!.contains('category_card_');
                return Material(
                  color: isCardImage ? Colors.transparent : const Color(0xFFF4FAF6),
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
                    child: isCardImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: CatalogImage(
                              image: category.image!,
                              fit: BoxFit.contain,
                              radius: 18,
                            ),
                          )
                        : Padding(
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
