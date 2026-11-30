import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/resources/app_text.dart';
import 'package:textiles/screens/user/category_products_screen.dart';
import 'package:textiles/screens/user/product_details_screen.dart';
import 'package:textiles/screens/user/search_screen.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/bottom_nav.dart';
import 'package:textiles/widgets/product_card.dart';
import 'package:textiles/widgets/user_drawer.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreRepository>();
    final banner = store.activeBanner;
    final arrivals = store.newArrivals;
    final allProducts = store.products;
    final categories = store.categories;

    return Scaffold(
      drawer: const UserDrawer(),
      appBar: const TextilesAppBar(
        title: AppText.brandTitle,
        titleColor: AppColors.green,
        showMenu: true,
        showCart: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          TextField(
            readOnly: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
            decoration: InputDecoration(
              hintText: 'Search T-Shirts, Linens...',
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              filled: true,
              fillColor: AppColors.field,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const Spacer(),
              GestureDetector(
                onTap: store.clearSearches,
                child: const Text(
                  'Clear All',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final term in (store.recentSearches.isNotEmpty
                    ? store.recentSearches
                    : const ['T-Shirts', 'Shirts', 'Pants', 'Short', 'Winter']))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        term,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                      backgroundColor: const Color(0xFFEDEDED),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SearchScreen(initialQuery: term),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (banner != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 200,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    banner.image.startsWith('http://') ||
                            banner.image.startsWith('https://')
                        ? Image.network(
                            banner.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: Color(0xFFE7E2D8)),
                          )
                        : Image.asset(
                            banner.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: Color(0xFFE7E2D8)),
                          ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.55),
                            Colors.black.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            banner.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.ink,
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const CategoryProductsScreen(
                                  categoryId: 'winter',
                                ),
                              ),
                            ),
                            child: Text('${banner.action}  →'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                'Categories',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => selectTab(context, 1),
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final cat in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _categoryBubble(
                      context,
                      label: cat.name,
                      image: cat.image,
                      icon: cat.icon,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CategoryProductsScreen(categoryId: cat.id),
                        ),
                      ),
                    ),
                  ),
                _moreBubble(context),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Arrivals',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'The latest curated textiles.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const CategoryProductsScreen(categoryId: 'new'),
                  ),
                ),
                child: const Text(
                  'View\nAll',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          arrivals.isEmpty
              ? Container(
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'No products added yet.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: arrivals.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.62,
                  ),
                  itemBuilder: (context, index) {
                    final product = arrivals[index];
                    return ProductCard(
                      product: product,
                      showHeart: true,
                      showRating: true,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductDetailsScreen(productId: product.id),
                        ),
                      ),
                    );
                  },
                ),
          if (allProducts.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                const Text(
                  'All Products',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Text(
                  '${allProducts.length} Items',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemBuilder: (context, index) {
                final product = allProducts[index];
                return ProductCard(
                  product: product,
                  showHeart: true,
                  showRating: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ProductDetailsScreen(productId: product.id),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
      bottomNavigationBar: const AppBottomNav(index: 0),
    );
  }

  Widget _categoryBubble(
    BuildContext context, {
    required String label,
    String? image,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    final hasImg = image != null && image.isNotEmpty;
    final isNetwork =
        hasImg && (image.startsWith('http://') || image.startsWith('https://'));
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            ClipOval(
              child: SizedBox(
                width: 68,
                height: 68,
                child: ColoredBox(
                  color: const Color(0xFFF3F1EC),
                  child: hasImg
                      ? (isNetwork
                          ? Image.network(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                icon ?? Icons.checkroom_outlined,
                                color: AppColors.green,
                              ),
                            )
                          : Image.asset(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                icon ?? Icons.checkroom_outlined,
                                color: AppColors.green,
                              ),
                            ))
                      : Icon(
                          icon ?? Icons.checkroom_outlined,
                          color: AppColors.green,
                          size: 28,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _moreBubble(BuildContext context) {
    return GestureDetector(
      onTap: () => selectTab(context, 1),
      child: const SizedBox(
        width: 76,
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Color(0xFFF3F1EC),
              child: Icon(Icons.more_horiz, color: AppColors.green, size: 28),
            ),
            SizedBox(height: 6),
            Text(
              'More',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
