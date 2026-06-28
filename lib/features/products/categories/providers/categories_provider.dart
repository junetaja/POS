import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoriesProvider = Provider<List<String>>(
  (ref) => ['All Menu', 'Soto', 'Condiments', 'Minuman'],
);

class CategoriesNotifier extends StateNotifier<List<String>> {
  CategoriesNotifier() : super(['All Menu', 'Soto', 'Condiments', 'Minuman']);
}
