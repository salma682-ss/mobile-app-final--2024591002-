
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
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState
    extends State<FavoritesScreen> {

  late Future<List<Meal>> mealsFuture;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<List<Meal>> getFavoriteMeals() async {
    List<Meal> meals = [];

    for (String id in widget.favoriteIds) {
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
  void didUpdateWidget(
      covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteIds.length !=
            widget.favoriteIds.length ||
        !oldWidget.favoriteIds.containsAll(
            widget.favoriteIds)) {
      loadFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.favoriteIds.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 65,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No favorite recipes yet!',
              style: TextStyle(fontSize: 17),
            ),
            SizedBox(height: 5),
            Text('Save your favorite meals here.'),
          ],
        ),
      );
    }

    return FutureBuilder<List<Meal>>(
      future: mealsFuture,
      builder: (context, snapshot) {

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unable to load favorites.',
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

        final meals = snapshot.data ?? [];

        if (meals.isEmpty) {
          return const Center(
            child: Text('No favorite recipes found.'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];

            return MealCard(
              meal: meal,
              onTap: () {
                widget.onMealTap(meal);
              },
            );
          },
        );
      },
    );
  }
}
