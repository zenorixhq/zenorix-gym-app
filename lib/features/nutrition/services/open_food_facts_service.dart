import 'dart:convert';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class OpenFoodFactsService {
  static const String _userAgent = 'Unit45GymApp - Flutter - Version 1.0';

  /// Searches Open Food Facts by keyword (e.g. "oats", "chicken", "banana")
  static Future<List<FoodModel>> searchFood(String query, {int pageSize = 20}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/cgi/search.pl?search_terms=${Uri.encodeComponent(cleanQuery)}&search_simple=1&action=process&json=1&page_size=$pageSize',
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        debugPrint('OpenFoodFacts search error: ${response.statusCode}');
        return [];
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic>? products = data['products'];

      if (products == null || products.isEmpty) {
        return [];
      }

      final List<FoodModel> results = [];
      for (final item in products) {
        if (item is Map<String, dynamic>) {
          final food = _parseProduct(item);
          if (food != null) {
            results.add(food);
          }
        }
      }

      return results;
    } catch (e) {
      debugPrint('OpenFoodFacts search exception: $e');
      return [];
    }
  }

  /// Fetches a specific product by barcode from Open Food Facts
  static Future<FoodModel?> fetchProductByBarcode(String barcode) async {
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return null;

    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$cleanBarcode.json',
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        debugPrint('OpenFoodFacts barcode HTTP error: ${response.statusCode}');
        return null;
      }

      final Map<String, dynamic> data = jsonDecode(response.body);
      final status = data['status'];
      if (status != 1 || data['product'] == null) {
        debugPrint('OpenFoodFacts: Product not found for barcode $cleanBarcode');
        return null;
      }

      final product = data['product'] as Map<String, dynamic>;
      return _parseProduct(product, fallbackId: cleanBarcode);
    } catch (e) {
      debugPrint('OpenFoodFacts barcode exception: $e');
      return null;
    }
  }

  static FoodModel? _parseProduct(
    Map<String, dynamic> item, {
    String? fallbackId,
  }) {
    try {
      final String? name = (item['product_name'] ??
              item['product_name_en'] ??
              item['brands'])
          ?.toString();

      if (name == null || name.trim().isEmpty) {
        return null;
      }

      final String id = item['code']?.toString() ??
          item['_id']?.toString() ??
          fallbackId ??
          name;

      final String? image = (item['image_front_url'] ??
              item['image_url'] ??
              item['image_front_small_url'] ??
              item['image_small_url'])
          ?.toString();

      final nutriments = item['nutriments'] as Map<String, dynamic>?;

      final double calories = _extractCalories(nutriments);
      final double carbs = _extractNutrient(nutriments, 'carbohydrates');
      final double protein = _extractNutrient(nutriments, 'proteins');
      final double fat = _extractNutrient(nutriments, 'fat');

      // Serving size parsing
      double servingSize = 100.0;
      String servingUnit = 'g';

      final servingQuantity = item['serving_quantity'];
      if (servingQuantity != null) {
        servingSize = _parseDouble(servingQuantity, 100.0);
      }

      final servingStr = item['serving_size']?.toString();
      if (servingStr != null && servingStr.isNotEmpty) {
        if (servingStr.toLowerCase().contains('ml')) {
          servingUnit = 'ml';
        } else if (servingStr.toLowerCase().contains('g')) {
          servingUnit = 'g';
        }
      }

      return FoodModel(
        id: id,
        name: name,
        image: image,
        servingSize: servingSize,
        servingUnit: servingUnit,
        calories: calories,
        carbs: carbs,
        protein: protein,
        fat: fat,
      );
    } catch (e) {
      debugPrint('OpenFoodFacts error parsing product: $e');
      return null;
    }
  }

  static double _extractCalories(Map<String, dynamic>? nutriments) {
    if (nutriments == null) return 0.0;
    final kcal = nutriments['energy-kcal_100g'] ??
        nutriments['energy-kcal_serving'] ??
        nutriments['energy-kcal'];
    if (kcal != null) {
      return _parseDouble(kcal).roundToDouble();
    }
    final kj = nutriments['energy_100g'] ?? nutriments['energy'];
    if (kj != null) {
      return (_parseDouble(kj) / 4.184).roundToDouble();
    }
    return 0.0;
  }

  static double _extractNutrient(
    Map<String, dynamic>? nutriments,
    String key,
  ) {
    if (nutriments == null) return 0.0;
    final val = nutriments['${key}_100g'] ??
        nutriments['${key}_serving'] ??
        nutriments[key];
    final parsed = _parseDouble(val);
    return double.parse(parsed.toStringAsFixed(1));
  }

  static double _parseDouble(dynamic value, [double defaultValue = 0.0]) {
    if (value == null) return defaultValue;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }
}
