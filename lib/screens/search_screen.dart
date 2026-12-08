
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';

class SearchScreen extends StatefulWidget {
  final MealApi api;
  final ValueChanged<Meal> onMealTap;

  const SearchScreen({
    super.key,
    required this.api,
    required this.onMealTap,
  });

  @override
  State<SearchScreen> createState() =>
      _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController =
      TextEditingController();

  Future<List<Meal>>? searchFuture;

  void searchMeals(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        searchFuture = null;
      });
      return;
    }

    setState(() {
      searchFuture = widget.api.searchMeals(query.trim());
    });
  }

  void clearSearch() {
    searchController.clear();

    setState(() {
      searchFuture = null;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        // Search Box
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: searchMeals,
            decoration: InputDecoration(
              hintText: 'Search recipes...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: clearSearch,
                icon: const Icon(Icons.clear),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),

        // Search Results
        Expanded(
          child: searchFuture == null
              ? const Center(
                  child: Text(
                    'Search for your favorite recipes!',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : FutureBuilder<List<Meal>>(
                  future: searchFuture,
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
                              'Search failed. Please try again.',
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                searchMeals(
                                  searchController.text,
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    final meals = snapshot.data ?? [];

                    if (meals.isEmpty) {
                      return const Center(
                        child: Text('No recipes found.'),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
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
        ),
      ],
    );
  }
}
