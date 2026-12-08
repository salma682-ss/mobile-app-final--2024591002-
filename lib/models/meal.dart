
class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String youtube;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtube = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];

    for (int i = 1; i <= 20; i++) {
      final name =
          (json['strIngredient$i'] ?? '').toString().trim();

      final measure =
          (json['strMeasure$i'] ?? '').toString().trim();

      if (name.isNotEmpty) {
        ingredients.add(
          measure.isEmpty ? name : '$measure $name',
        );
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? 'Unknown meal').toString(),
      thumbnail: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions:
          (json['strInstructions'] ?? '').toString(),
      youtube: (json['strYoutube'] ?? '').toString(),
      ingredients: ingredients,
    );
  }
}
