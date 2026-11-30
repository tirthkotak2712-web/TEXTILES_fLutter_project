import 'package:flutter/material.dart';
import 'package:textiles/resources/app_images.dart';

class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.image,
    this.blurb = 'This is best collection of Shop',
    this.onHome = false,
    this.onGrid = false,
    this.order = 99,
  });

  final String id;
  final String name;
  final IconData icon;
  final String? image;
  final String blurb;
  final bool onHome;
  final bool onGrid;
  final int order;

  /// Factory used when reading from Firestore.
  factory StoreCategory.fromFirestore({
    required String id,
    required String name,
    required String blurb,
    required bool onHome,
    required bool onGrid,
    String? image,
    int order = 99,
  }) {
    return StoreCategory(
      id: id,
      name: name,
      icon: _iconForCategory(id),
      blurb: blurb,
      onHome: onHome,
      onGrid: onGrid,
      image: image ?? _imageForCategory(id),
      order: order,
    );
  }

  static String? _imageForCategory(String id) => switch (id) {
        'tshirts' => AppImages.categoryTshirts,
        'shirts' => AppImages.categoryShirts,
        'pants' => AppImages.categoryPants,
        'shorts' => AppImages.categoryShort,
        'winter' => AppImages.categoryWinter,
        _ => null,
      };

  /// Maps category IDs to Material icons.
  static IconData _iconForCategory(String id) => switch (id) {
        'tshirts' => Icons.checkroom_outlined,
        'shirts' => Icons.dry_cleaning_outlined,
        'jeans' => Icons.straighten,
        'pants' => Icons.straighten,
        'shorts' => Icons.short_text,
        'winter' => Icons.ac_unit_outlined,
        'hoodies' => Icons.checkroom,
        'jackets' => Icons.checkroom,
        'blazers' => Icons.business_center_outlined,
        'accessories' => Icons.shopping_bag_outlined,
        _ => Icons.category_outlined,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'blurb': blurb,
        'onHome': onHome,
        'onGrid': onGrid,
        'image': image,
        'order': order,
      };
}
