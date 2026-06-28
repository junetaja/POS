import 'package:flutter/material.dart';

class CategoryItem {
  final int id;
  final String name;
  final IconData icon;
  final String category;

  CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.category,
  });

  CategoryItem copyWith({
    int? id,
    String? name,
    IconData? icon,
    String? category,
  }) {
    return CategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      category: category ?? this.category,
    );
  }
}
