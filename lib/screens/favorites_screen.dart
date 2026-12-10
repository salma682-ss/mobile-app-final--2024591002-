import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';

class FavoritesScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final MealApi api;
  final ValueChanged<Meal> onMealTap;

  const FavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.api,
    required this.onMealTap,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Meal>> mealsFuture;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<List<Meal>> getFavoriteMeals() async {
    final List<Meal> meals = [];

    for (final id in widget.favoriteIds) {
      final meal = await widget.api.fetchMealDetails(id);

      if (meal != null) {
        meals.add(meal);
      }
    }

    return meals;
  }

  void loadFavorites() {
    mealsFuture = getFavoriteMeals();
  }

  void retry() {
    setState(() {
      loadFavorites();
    });
  }

  @override
  void didUpdateWidget(covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteIds.length != widget.favoriteIds.length ||
        !oldWidget.favoriteIds.containsAll(widget.favoriteIds)) {
      loadFavorites();
    }
  }

  Widget emptyFavorites() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border,
              size: 55,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No favorite recipes yet!',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Save your favorite meals here.',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget errorMessage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 50, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'Unable to load favorites.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.favoriteIds.isEmpty) {
      return emptyFavorites();
    }

    return FutureBuilder<List<Meal>>(
      future: mealsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return errorMessage();
        }

        final meals = snapshot.data ?? [];

        if (meals.isEmpty) {
          return const Center(
            child: Text(
              'No favorite recipes found.',
              style: TextStyle(fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];

            return MealCard(meal: meal, onTap: () => widget.onMealTap(meal));
          },
        );
      },
    );
  }
}
