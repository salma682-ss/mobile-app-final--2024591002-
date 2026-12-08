import 'package:flutter/material.dart';

import 'models/category.dart';
import 'models/meal.dart';

import 'services/meal_api.dart';
import 'services/favorites_storage.dart';

import 'screens/home_screen.dart';
import 'screens/meal_list_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/search_screen.dart';
import 'screens/favorites_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RecipeExplorerApp());
}

class RecipeExplorerApp extends StatelessWidget {
  const RecipeExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Explorer',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        scaffoldBackgroundColor: const Color(0xFFFFFBF6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFBF6),
          centerTitle: false,
        ),
        useMaterial3: true,
      ),

      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final MealApi api = MealApi();
  final FavoritesStorage storage = FavoritesStorage();

  Set<String> favoriteIds = {};

  int selectedIndex = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final saved = await storage.loadFavorites();

    if (!mounted) return;

    setState(() {
      favoriteIds = saved;
      loading = false;
    });
  }

  Future<void> updateFavorite(Meal meal, bool isFavorite) async {
    setState(() {
      if (isFavorite) {
        favoriteIds.add(meal.id);
      } else {
        favoriteIds.remove(meal.id);
      }

      favoriteIds = Set<String>.from(favoriteIds);
    });

    await storage.saveFavorites(favoriteIds);
  }

  void openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return MealDetailScreen(
            meal: meal,
            api: api,
            isFavorite: favoriteIds.contains(meal.id),
            onFavoriteChanged: (value) {
              updateFavorite(meal, value);
            },
          );
        },
      ),
    );
  }

  void openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return MealListScreen(
            category: category,
            api: api,
            onMealTap: openMeal,
          );
        },
      ),
    );
  }

  Future<void> openRandomMeal() async {
    try {
      final meal = await api.fetchRandomMeal();

      if (!mounted) return;

      if (meal != null) {
        openMeal(meal);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load random recipe.')),
      );
    }
  }

  void showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Food Explorer',
      applicationVersion: '1.0.0',
      children: const [
        Text('Created by: YOUR NAME'),
        Text('Student ID: YOUR STUDENT ID'),
        Text('Flutter Recipe Explorer Project'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(api: api, onCategoryTap: openCategory),

      SearchScreen(api: api, onMealTap: openMeal),

      FavoritesScreen(
        key: ValueKey(favoriteIds.join(',')),
        favoriteIds: favoriteIds,
        api: api,
        onMealTap: openMeal,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Food Explorer',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            onPressed: showAbout,
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
          ),

          IconButton(
            onPressed: openRandomMeal,
            icon: const Icon(Icons.casino_outlined),
            tooltip: 'Random Recipe',
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(index: selectedIndex, children: pages),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),

          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
