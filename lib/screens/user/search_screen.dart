import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/screens/user/product_details_screen.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/bottom_nav.dart';
import 'package:textiles/widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _query = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreRepository>();
    final results = _query.text.trim().isEmpty ? const [] : store.search(_query.text);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(onPressed: () => goBack(context), icon: const Icon(Icons.arrow_back)),
                  Expanded(
                    child: TextField(
                      controller: _query,
                      autofocus: widget.initialQuery.isEmpty,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: store.rememberSearch,
                      decoration: InputDecoration(
                        hintText: 'Search T-Shirts,...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  _query.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.field,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_query.text.trim().isEmpty)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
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
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final term in (store.recentSearches.isNotEmpty
                            ? store.recentSearches
                            : const ['T-Shirts', 'Shirts', 'Pants', 'Short', 'Winter']))
                          ActionChip(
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
                            onPressed: () {
                              _query.text = term;
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: results.isEmpty
                    ? const Center(
                        child: Text(
                          'No products found.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: results.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (context, index) {
                          final product = results[index];
                          return ProductCard(
                            product: product,
                            showRating: true,
                            onTap: () {
                              store.rememberSearch(_query.text);
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ProductDetailsScreen(
                                    productId: product.id,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(index: 0),
    );
  }
}
