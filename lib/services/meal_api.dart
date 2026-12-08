
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<dynamic> getData(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  // Get all categories
  Future<List<Category>> fetchCategories() async {
    final data = await getData('categories.php');

    final List list = data['categories'] ?? [];

    return list
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // Get meals by category
  Future<List<Meal>> fetchMealsByCategory(
      String category) async {
    final data = await getData(
      'filter.php?c=${Uri.encodeQueryComponent(category)}',
    );

    final List list = data['meals'] ?? [];

    return list
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  // Get full meal details
  Future<Meal?> fetchMealDetails(String id) async {
    final data = await getData('lookup.php?i=$id');

    final List? list = data['meals'];

    if (list == null || list.isEmpty) {
      return null;
    }

    return Meal.fromJson(list.first);
  }

  // Search meals
  Future<List<Meal>> searchMeals(String query) async {
    final data = await getData(
      'search.php?s=${Uri.encodeQueryComponent(query)}',
    );

    final List list = data['meals'] ?? [];

    return list
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  // Random meal (bonus)
  Future<Meal?> fetchRandomMeal() async {
    final data = await getData('random.php');

    final List? list = data['meals'];

    if (list == null || list.isEmpty) {
      return null;
    }

    return Meal.fromJson(list.first);
  }
}
