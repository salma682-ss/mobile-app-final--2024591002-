
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatefulWidget {
  final Category category;
  final MealApi api;
  final ValueChanged<Meal> onMealTap;

  const MealListScreen({
    super.key,
    required this.category,
    required this.api,
    required this.onMealTap,
  });

  @override
  State<MealListScreen> createState() =>
      _MealListScreenState();
}

class _MealListScreenState
    extends State<MealListScreen> {

  late Future<List<Meal>> mealsFuture;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  void loadMeals() {
    mealsFuture = widget.api.fetchMealsByCategory(
      widget.category.name,
    );
  }

  void retry() {
    setState(() {
      loadMeals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
      ),
      body: FutureBuilder<List<Meal>>(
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
                  const Text('Failed to load meals'),
                  const SizedBox(height: 10),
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
              child: Text('No meals found'),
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
      ),
    );
  }
}
