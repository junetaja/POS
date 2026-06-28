import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/ingredient_provider.dart';

class IngredientPage extends ConsumerWidget {
  const IngredientPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingredients = ref.watch(ingredientsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ingredients')),

      body: ingredients.when(
        data: (items) {
          return ListView.builder(
            itemCount: items.length,

            itemBuilder: (_, index) {
              final item = items[index];

              return ListTile(
                title: Text(item.name),

                subtitle: Text('Stock: ${item.currentStock}'),

                trailing: item.currentStock <= item.minimumStock
                    ? const Icon(Icons.warning, color: Colors.orange)
                    : null,
              );
            },
          );
        },

        loading: () => const CircularProgressIndicator(),

        error: (e, _) => Text(e.toString()),
      ),
    );
  }
}
