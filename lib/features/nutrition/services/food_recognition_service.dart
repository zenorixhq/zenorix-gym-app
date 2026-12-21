import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FoodRecognitionException implements Exception {
  final String message;
  const FoodRecognitionException(this.message);

  @override
  String toString() => message;
}

class RecognizedFoodItem {
  final String name;
  final int servingSize;
  final String servingUnit;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const RecognizedFoodItem({
    required this.name,
    this.servingSize = 100,
    this.servingUnit = 'g',
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory RecognizedFoodItem.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value is num) return value.toDouble().clamp(0, 10000);
      if (value is String) return (double.tryParse(value) ?? 0).clamp(0, 10000);
      return 0;
    }

    int toInt(dynamic value, {int fallback = 100}) {
      final parsed = value is num
          ? value.round()
          : (value is String ? double.tryParse(value)?.round() : null);
      if (parsed == null || parsed <= 0) return fallback;
      return parsed;
    }

    final rawName = (json['name']?.toString() ?? '').trim();
    final rawUnit = (json['servingUnit']?.toString() ?? 'g').trim();

    return RecognizedFoodItem(
      name: rawName.isEmpty ? 'Food item' : rawName,
      servingSize: toInt(json['servingSize']),
      servingUnit: rawUnit.isEmpty ? 'g' : rawUnit,
      calories: toDouble(json['calories']),
      protein: toDouble(json['protein']),
      carbs: toDouble(json['carbs']),
      fat: toDouble(json['fat']),
    );
  }

  FoodModel toFoodModel({required String id}) {
    return FoodModel(
      id: id,
      name: name,
      servingSize: servingSize.toDouble(),
      servingUnit: servingUnit,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
  }
}

class FoodRecognitionResult {
  final bool isFood;
  final String mealName;
  final String confidence;
  final String notes;
  final List<RecognizedFoodItem> items;

  const FoodRecognitionResult({
    required this.isFood,
    required this.mealName,
    this.confidence = 'medium',
    this.notes = '',
    this.items = const [],
  });

  factory FoodRecognitionResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <RecognizedFoodItem>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(
            RecognizedFoodItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final rawConfidence = (json['confidence']?.toString() ?? 'medium')
        .trim()
        .toLowerCase();
    final confidence = const {'high', 'medium', 'low'}.contains(rawConfidence)
        ? rawConfidence
        : 'medium';

    final rawMealName = (json['mealName']?.toString() ?? '').trim();
    final isFood = json['isFood'] == true && items.isNotEmpty;

    return FoodRecognitionResult(
      isFood: isFood,
      mealName: rawMealName.isNotEmpty
          ? rawMealName
          : (items.isNotEmpty ? items.first.name : 'Meal'),
      confidence: confidence,
      notes: (json['notes']?.toString() ?? '').trim(),
      items: items,
    );
  }

  FoodModel toCombinedFoodModel({String? idPrefix}) {
    final prefix = idPrefix ?? 'ai_${DateTime.now().millisecondsSinceEpoch}';
    final totalCalories = items.fold<double>(0, (sum, i) => sum + i.calories);
    final totalProtein = items.fold<double>(0, (sum, i) => sum + i.protein);
    final totalCarbs = items.fold<double>(0, (sum, i) => sum + i.carbs);
    final totalFat = items.fold<double>(0, (sum, i) => sum + i.fat);

    if (items.length == 1) {
      return items.first.toFoodModel(id: '${prefix}_0');
    }

    return FoodModel(
      id: prefix,
      name: mealName,
      servingSize: 1,
      servingUnit: 'plate',
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fat: totalFat,
    );
  }

  List<FoodModel> toFoodModels({String? idPrefix}) {
    final prefix = idPrefix ?? 'ai_${DateTime.now().millisecondsSinceEpoch}';
    return [
      for (int i = 0; i < items.length; i++)
        items[i].toFoodModel(id: '${prefix}_$i'),
    ];
  }
}

class FoodRecognitionService {
  static const int _maxImageBytes = 3 * 1024 * 1024;
  static const Duration _timeout = Duration(seconds: 25);

  static String inferMimeType(XFile image) {
    final explicit = (image.mimeType ?? '').trim().toLowerCase();
    if (explicit == 'image/png' ||
        explicit == 'image/webp' ||
        explicit == 'image/jpeg') {
      return explicit;
    }
    if (explicit == 'image/jpg') {
      return 'image/jpeg';
    }

    final lowerName = image.name.toLowerCase();
    if (lowerName.endsWith('.png')) return 'image/png';
    if (lowerName.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  static Future<FoodRecognitionResult> recognizeBytes(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
    String? hint,
  }) async {
    if (bytes.isEmpty) {
      throw const FoodRecognitionException('Captured image was empty.');
    }
    if (bytes.length > _maxImageBytes) {
      throw const FoodRecognitionException(
        'Photo is too large. Please retake closer or pick a smaller image.',
      );
    }

    try {
      final response = await Supabase.instance.client.functions
          .invoke(
            'food-recognize',
            body: {
              'imageBase64': base64Encode(bytes),
              'mimeType': mimeType,
              if (hint != null && hint.trim().isNotEmpty) 'hint': hint.trim(),
            },
          )
          .timeout(_timeout);

      final data = response.data;
      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        if (map['error'] != null) {
          throw FoodRecognitionException(map['error'].toString());
        }
        return FoodRecognitionResult.fromJson(map);
      }

      if (data is String && data.trim().isNotEmpty) {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          if (map['error'] != null) {
            throw FoodRecognitionException(map['error'].toString());
          }
          return FoodRecognitionResult.fromJson(map);
        }
      }

      throw const FoodRecognitionException(
        'Unexpected response from food recognition service.',
      );
    } on FoodRecognitionException {
      rethrow;
    } on TimeoutException {
      throw const FoodRecognitionException(
        'Recognition timed out. Please try again on a stronger connection.',
      );
    } on FunctionException catch (e) {
      if (e.status == 503) {
        throw const FoodRecognitionException(
          'AI food scanner is not configured yet (missing GEMINI_API_KEY).',
        );
      }
      if (e.status == 404) {
        throw const FoodRecognitionException(
          'Food scanner backend (food-recognize) is not deployed yet.',
        );
      }
      throw FoodRecognitionException(
        'Could not analyze photo right now (HTTP ${e.status}).',
      );
    } catch (e) {
      throw const FoodRecognitionException(
        'Unable to reach AI food scanner. Check your connection and try again.',
      );
    }
  }

  static Future<FoodRecognitionResult> recognizeImage(
    XFile image, {
    String? hint,
  }) async {
    final bytes = await image.readAsBytes();
    return recognizeBytes(
      bytes,
      mimeType: inferMimeType(image),
      hint: hint,
    );
  }
}
