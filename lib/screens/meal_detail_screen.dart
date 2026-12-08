
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';

class MealDetailScreen extends StatefulWidget {
  final Meal meal;
  final MealApi api;
  final bool isFavorite;
  final ValueChanged<bool> onFavoriteChanged;

  const MealDetailScreen({
    super.key,
    required this.meal,
    required this.api,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  State<MealDetailScreen> createState() =>
      _MealDetailScreenState();
}

class _MealDetailScreenState
    extends State<MealDetailScreen> {

  late Future<Meal?> mealFuture;
  late bool favorite;

  @override
  void initState() {
    super.initState();

    favorite = widget.isFavorite;

    mealFuture =
        widget.api.fetchMealDetails(widget.meal.id);
  }

  void toggleFavorite() {
    setState(() {
      favorite = !favorite;
    });

    widget.onFavoriteChanged(favorite);
  }

  void retry() {
    setState(() {
      mealFuture =
          widget.api.fetchMealDetails(widget.meal.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              favorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: favorite ? Colors.red : null,
            ),
            tooltip: 'Add to Favorites',
          ),
        ],
      ),

      body: FutureBuilder<Meal?>(
        future: mealFuture,
        builder: (context, snapshot) {

          // Loading
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Unable to load recipe details.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: retry,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final meal = snapshot.data;

          if (meal == null) {
            return const Center(
              child: Text('Recipe not found.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // Recipe Image
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  meal.thumbnail,
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const SizedBox(
                      height: 230,
                      child: Icon(
                        Icons.restaurant,
                        size: 60,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Recipe Name
              Text(
                meal.name,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // Category
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    label: Text(
                      meal.category.isEmpty
                          ? 'Recipe'
                          : meal.category,
                    ),
                  ),
                  Chip(
                    label: Text(
                      meal.area.isEmpty
                          ? 'Unknown area'
                          : meal.area,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Ingredients
              const Text(
                'Ingredients',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              if (meal.ingredients.isEmpty)
                const Text('No ingredients available.')
              else
                ...meal.ingredients.map(
                  (ingredient) => ListTile(
                    leading: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.deepOrange,
                    ),
                    title: Text(ingredient),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),

              const SizedBox(height: 20),

              // Instructions
              const Text(
                'Cooking Instructions',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                meal.instructions.isEmpty
                    ? 'No instructions available.'
                    : meal.instructions,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
