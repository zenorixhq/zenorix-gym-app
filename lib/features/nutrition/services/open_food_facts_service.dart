import 'dart:convert';
import 'package:fitnessapp/core/auth/user_scope.dart';
import 'package:fitnessapp/features/nutrition/data/fitness_food_database.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OpenFoodFactsService {
  static const String _userAgent =
      'Unit45GymApp - Flutter - Version 1.0 (contact@zenorix.com)';
  static const String _barcodeCacheKey = 'u45_barcode_cache_v1';
  static final Map<String, FoodModel> _memoryCache = {};

  /// Searches both the curated fitness database and Open Food Facts with strict relevance filtering
  static Future<List<FoodModel>> searchFood(String query, {int pageSize = 15}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return FitnessFoodDatabase.stapleFoods;
    }

    // 1. Search core fitness staples first (instant & exact)
    final stapleMatches = FitnessFoodDatabase.search(cleanQuery);

    // 2. Query Open Food Facts with relevance filtering
    List<FoodModel> onlineResults = [];
    try {
      final uri = Uri.parse(
        'https://en.openfoodfacts.org/cgi/search.pl?search_terms=${Uri.encodeComponent(cleanQuery)}&search_simple=1&action=process&json=1&page_size=$pageSize&lc=en&sort_by=unique_scans_n',
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': _userAgent,
          'Accept': 'application/json',
          'Accept-Language': 'en-US,en;q=0.9',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic>? products = data['products'];

        if (products != null && products.isNotEmpty) {
          final queryKeywords =
              cleanQuery.toLowerCase().split(' ').where((w) => w.isNotEmpty).toList();

          for (final item in products) {
            if (item is Map<String, dynamic>) {
              final food = _parseProduct(item);
              if (food != null) {
                // Strict title filter: Must actually contain one of the search keywords
                final lowerName = food.name.toLowerCase();
                final matchesTitle = queryKeywords.any((kw) => lowerName.contains(kw));

                if (matchesTitle) {
                  onlineResults.add(food);
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('OpenFoodFacts search offline or timed out: $e');
    }

    // 3. Merge: Core staples first, followed by online results (no duplicate names)
    final Map<String, FoodModel> merged = {};

    for (final staple in stapleMatches) {
      merged[staple.name.toLowerCase().trim()] = staple;
    }

    for (final item in onlineResults) {
      final key = item.name.toLowerCase().trim();
      if (!merged.containsKey(key)) {
        merged[key] = item;
      }
    }

    return merged.values.toList();
  }

  /// Returns a locally cached (or custom-saved) product for [barcode], if present.
  static Future<FoodModel?> getCachedBarcodeFood(String barcode) async {
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return null;
    if (_memoryCache.containsKey(cleanBarcode)) {
      return _memoryCache[cleanBarcode];
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(UserScope.scopedKey(_barcodeCacheKey));
      if (raw == null || raw.isEmpty) return null;
      final Map<String, dynamic> map = jsonDecode(raw);
      final item = map[cleanBarcode];
      if (item is Map<String, dynamic>) {
        final food = _foodFromCacheJson(item);
        _memoryCache[cleanBarcode] = food;
        return food;
      }
    } catch (e) {
      debugPrint('OpenFoodFacts cache read error: $e');
    }
    return null;
  }

  /// Saves a fetched or user-created [food] under [barcode] for instant future scans.
  static Future<void> saveCustomBarcodeFood(
    String barcode,
    FoodModel food,
  ) async {
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return;
    _memoryCache[cleanBarcode] = food;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = UserScope.scopedKey(_barcodeCacheKey);
      final raw = prefs.getString(key);
      final Map<String, dynamic> map =
          (raw != null && raw.isNotEmpty) ? jsonDecode(raw) : {};
      map[cleanBarcode] = _foodToCacheJson(food);
      await prefs.setString(key, jsonEncode(map));
    } catch (e) {
      debugPrint('OpenFoodFacts cache write error: $e');
    }
  }

  static Map<String, dynamic> _foodToCacheJson(FoodModel f) => {
        'id': f.id,
        'name': f.name,
        'image': f.image,
        'servingSize': f.servingSize,
        'servingUnit': f.servingUnit,
        'calories': f.calories,
        'carbs': f.carbs,
        'protein': f.protein,
        'fat': f.fat,
      };

  static FoodModel _foodFromCacheJson(Map<String, dynamic> json) => FoodModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Food',
        image: json['image']?.toString(),
        servingSize: (json['servingSize'] as num?)?.toDouble() ?? 100.0,
        servingUnit: json['servingUnit']?.toString() ?? 'g',
        calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
        carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
        protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
        fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      );

  /// Fetches a specific product by barcode from local cache or Open Food Facts
  static Future<FoodModel?> fetchProductByBarcode(String barcode) async {
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return null;

    final cached = await getCachedBarcodeFood(cleanBarcode);
    if (cached != null) return cached;

    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$cleanBarcode.json',
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 6));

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
      final parsed = _parseProduct(product, fallbackId: cleanBarcode);
      if (parsed != null) {
        await saveCustomBarcodeFood(cleanBarcode, parsed);
      }
      return parsed;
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
      final String? name = (item['product_name_en'] ??
              item['product_name'] ??
              item['brands'])
          ?.toString();

      if (name == null || name.trim().isEmpty) {
        return null;
      }

      final String id = item['code']?.toString() ??
          item['_id']?.toString() ??
          fallbackId ??
          name;

      final String? image = (item['image_front_small_url'] ??
              item['image_front_url'] ??
              item['image_url'] ??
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
