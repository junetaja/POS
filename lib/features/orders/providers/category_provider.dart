import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/orders/models/category_item.dart';

final orderTypeProvider =
    StateNotifierProvider<CategoryNotifier, List<CategoryItem>>(
      (ref) => CategoryNotifier(),
    );

class CategoryNotifier extends StateNotifier<List<CategoryItem>> {
  CategoryNotifier()
    : super([
        CategoryItem(
          id: 1,
          name: 'Dine In',
          category: 'Dine In',
          icon: Icons.restaurant,
        ),
        CategoryItem(
          id: 2,
          name: 'Take Away',
          category: 'Take Away',
          icon: Icons.shopping_bag,
        ),
        CategoryItem(
          id: 3,
          name: 'GRAB FOOD',
          category: 'ONLINE',
          icon: Icons.delivery_dining,
        ),
        CategoryItem(
          id: 4,
          name: 'GO FOOD',
          category: 'ONLINE',
          icon: Icons.delivery_dining,
        ),
        CategoryItem(
          id: 5,
          name: 'SHOPEE FOOD',
          category: 'ONLINE',
          icon: Icons.delivery_dining,
        ),
        CategoryItem(
          id: 6,
          name: 'MEMBER',
          category: 'MEMBER',
          icon: Icons.person,
        ),
      ]);

  void addCategory(CategoryItem category) {
    state = [...state, category];
  }

  void updateCategory(String id, String newName, IconData newIcon) {
    final index = state.indexWhere((cat) => cat.id == id);
    if (index != -1) {
      final updatedCategory = state[index].copyWith(
        name: newName,
        icon: newIcon,
      );
      final updatedState = [...state];
      updatedState[index] = updatedCategory;
      state = updatedState;
    }
  }

  void removeCategory(String id) {
    state = state.where((cat) => cat.id != id).toList();
  }
}
