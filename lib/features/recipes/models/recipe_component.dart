class RecipeComponent {
  final int? ingredientId;
  final String name;
  final double quantity;
  final String unit;
  final bool isSubRecipe;

  RecipeComponent({
    this.ingredientId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.isSubRecipe,
  });
}
