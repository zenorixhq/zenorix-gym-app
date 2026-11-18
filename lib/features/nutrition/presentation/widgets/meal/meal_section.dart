import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/app/theme/app_typography.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_card.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class MealSection extends StatefulWidget {
  const MealSection({super.key});

  @override
  State<MealSection> createState() => _MealSectionState();
}

class _MealSectionState extends State<MealSection> {
  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  void _loadMeals() {
    NutritionService.fetchTodayMealLogs();
  }

  List<FoodModel> _extractFoods(
    List<Map<String, dynamic>> logs,
    MealType type,
    DateTime targetDate,
  ) {
    final target = type.name.toLowerCase().trim();
    return logs
        .where((log) {
          final actual = (log['meal_type'] ?? '').toString().toLowerCase().trim();
          final matchesType = actual == target ||
              actual.replaceAll('s', '') == target.replaceAll('s', '');
          if (!matchesType) return false;

          final rawDt = DateTime.tryParse(log['created_at']?.toString() ?? '');
          if (rawDt != null) {
            final localDt = rawDt.toLocal();
            return localDt.year == targetDate.year &&
                localDt.month == targetDate.month &&
                localDt.day == targetDate.day;
          } else {
            final now = DateTime.now();
            return NutritionService.isSameDay(targetDate, now);
          }
        })
        .map((log) {
          return FoodModel(
            id: log['id']?.toString() ?? '',
            name: log['food_name'] ?? 'Logged Food',
            calories: (log['calories'] as num?)?.toDouble() ?? 0.0,
            carbs: (log['carbs'] as num?)?.toDouble() ?? 0.0,
            protein: (log['protein'] as num?)?.toDouble() ?? 0.0,
            fat: (log['fat'] as num?)?.toDouble() ?? 0.0,
            servingSize: (log['serving_size'] as num?)?.toDouble() ?? 100.0,
            servingUnit: log['serving_unit'] ?? 'g',
            image: log['image_url'],
          );
        })
        .toList();
  }

  int _calculateCalories(List<FoodModel> foods) {
    return foods.fold<int>(0, (sum, food) => sum + food.calories.round());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Eaten'.toUpperCase(), style: AppTypography.sectionLabel),
            IconButton(
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedReload,
                size: 16,
                color: AppColors.textMuted,
              ),
              onPressed: _loadMeals,
              tooltip: 'Refresh logged meals',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        ValueListenableBuilder<DateTime>(
          valueListenable: NutritionService.selectedDateNotifier,
          builder: (context, selectedDate, _) {
            return ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: NutritionService.mealLogsNotifier,
              builder: (context, logs, _) {
                final breakfastFoods =
                    _extractFoods(logs, MealType.breakfast, selectedDate);
                final lunchFoods =
                    _extractFoods(logs, MealType.lunch, selectedDate);
                final dinnerFoods =
                    _extractFoods(logs, MealType.dinner, selectedDate);
                final snackFoods =
                    _extractFoods(logs, MealType.snacks, selectedDate);

                return Column(
                  children: [
                    MealCard(
                      type: MealType.breakfast,
                      consumedCalories: '${_calculateCalories(breakfastFoods)}',
                      totalCalories: '450',
                      foods: breakfastFoods,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    MealCard(
                      type: MealType.lunch,
                      consumedCalories: '${_calculateCalories(lunchFoods)}',
                      totalCalories: '700',
                      foods: lunchFoods,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    MealCard(
                      type: MealType.dinner,
                      consumedCalories: '${_calculateCalories(dinnerFoods)}',
                      totalCalories: '650',
                      foods: dinnerFoods,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    MealCard(
                      type: MealType.snacks,
                      consumedCalories: '${_calculateCalories(snackFoods)}',
                      totalCalories: '250',
                      foods: snackFoods,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}
