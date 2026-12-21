import 'dart:typed_data';

import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/badges/services/achievement_notification_service.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/services/nutrition_service.dart';
import 'package:fitnessapp/shared/widgets/action_success_toast.dart';
import 'package:fitnessapp/shared/widgets/app_network_image.dart';
import 'package:fitnessapp/shared/widgets/pro_action_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class FoodResultBottomSheet extends StatefulWidget {
  final FoodModel? food;
  final MealType defaultMealType;
  final Uint8List? previewBytes;
  final String? confidence;
  final String? aiNotes;
  final List<FoodModel>? recognizedItems;

  const FoodResultBottomSheet({
    super.key,
    this.food,
    this.defaultMealType = MealType.snacks,
    this.previewBytes,
    this.confidence,
    this.aiNotes,
    this.recognizedItems,
  });

  @override
  State<FoodResultBottomSheet> createState() => _FoodResultBottomSheetState();
}

class _FoodResultBottomSheetState extends State<FoodResultBottomSheet> {
  int _servings = 1;
  late MealType _selectedMeal;
  late Set<int> _selectedItemIndices;

  @override
  void initState() {
    super.initState();
    _selectedMeal = widget.defaultMealType;
    final items = widget.recognizedItems;
    _selectedItemIndices = items != null
        ? Set<int>.from(List.generate(items.length, (i) => i))
        : <int>{};
  }

  FoodModel get _food {
    final items = widget.recognizedItems;
    if (items != null && items.length > 1) {
      final active = [
        for (int i = 0; i < items.length; i++)
          if (_selectedItemIndices.contains(i)) items[i],
      ];
      if (active.isNotEmpty) {
        return FoodModel(
          id: widget.food?.id ?? 'ai_plate',
          name: active.length == items.length
              ? (widget.food?.name ?? active.first.name)
              : active.map((e) => e.name).join(' + '),
          servingSize: 1,
          servingUnit: 'plate',
          calories: active.fold(0.0, (s, e) => s + e.calories),
          protein: active.fold(0.0, (s, e) => s + e.protein),
          carbs: active.fold(0.0, (s, e) => s + e.carbs),
          fat: active.fold(0.0, (s, e) => s + e.fat),
        );
      }
    }

    return widget.food ??
        const FoodModel(
          id: 'sample-lays',
          name: "Lay's® Classic Potato Chips",
          image: 'https://images.openfoodfacts.org/images/products/002/840/004/0044/front_en.13.400.jpg',
          servingSize: 100,
          servingUnit: 'g',
          calories: 536,
          carbs: 53,
          protein: 7,
          fat: 35,
        );
  }

  bool get _hasActiveSelection {
    final items = widget.recognizedItems;
    if (items != null && items.length > 1) {
      return _selectedItemIndices.isNotEmpty;
    }
    return true;
  }

  Color _confidenceColor(String confidence) {
    switch (confidence.toLowerCase()) {
      case 'high':
        return const Color(0xFF22C55E);
      case 'low':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFFC084FC);
    }
  }

  String _confidenceLabel(String confidence) {
    switch (confidence.toLowerCase()) {
      case 'high':
        return 'AI • High confidence';
      case 'low':
        return 'AI • Estimated';
      default:
        return 'AI • Medium confidence';
    }
  }

  @override
  Widget build(BuildContext context) {
    final food = _food;
    final int totalCalories = (food.calories * _servings).round();
    final String totalProtein = (food.protein * _servings).toStringAsFixed(1);
    final String totalCarbs = (food.carbs * _servings).toStringAsFixed(1);
    final String totalFat = (food.fat * _servings).toStringAsFixed(1);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4B5563),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Food Header (Image & Title)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: widget.previewBytes != null
                          ? Image.memory(
                              widget.previewBytes!,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            )
                          : (food.image != null && food.image!.isNotEmpty
                              ? AppNetworkImage(
                                  imageUrl: food.image,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 64,
                                  height: 64,
                                  color: Colors.grey.shade800,
                                  child: const Icon(
                                    Icons.fastfood,
                                    color: Colors.white54,
                                  ),
                                )),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            food.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: "ClashDisplay",
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            "Serving: ${food.servingSize}${food.servingUnit} (per serving)",
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (widget.confidence != null &&
                              widget.confidence!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _confidenceColor(widget.confidence!)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _confidenceColor(widget.confidence!)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                _confidenceLabel(widget.confidence!),
                                style: TextStyle(
                                  color: _confidenceColor(widget.confidence!),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          if (widget.aiNotes != null &&
                              widget.aiNotes!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.aiNotes!,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (widget.recognizedItems != null &&
                    widget.recognizedItems!.length > 1) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    "DETECTED ITEMS (${_selectedItemIndices.length}/${widget.recognizedItems!.length})",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Column(
                    children: [
                      for (int i = 0; i < widget.recognizedItems!.length; i++)
                        Builder(
                          builder: (context) {
                            final item = widget.recognizedItems![i];
                            final selected = _selectedItemIndices.contains(i);
                            return InkWell(
                              onTap: () {
                                setState(() {
                                  if (selected) {
                                    _selectedItemIndices.remove(i);
                                  } else {
                                    _selectedItemIndices.add(i);
                                  }
                                });
                              },
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      size: 20,
                                      color: selected
                                          ? const Color(0xFF9132DB)
                                          : Colors.white38,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '${item.name} (${item.servingSize}${item.servingUnit})',
                                        style: TextStyle(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white54,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${item.calories.round()} kcal',
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white70
                                            : Colors.white38,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),

                // Meal Destination Selector
                Text(
                  "DESTINATION MEAL",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  children: MealType.values.map((type) {
                    final isSelected = type == _selectedMeal;
                    final config = mealTypeConfigs[type]!;
                    return ChoiceChip(
                      label: Text(config.title),
                      selected: isSelected,
                      selectedColor: const Color(0xFF9132DB),
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedMeal = type);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Macros Overview
                Row(
                  children: [
                    _NutritionItem(value: '$totalCalories', label: 'KCAL'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '${totalProtein}g', label: 'PROTEIN'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '${totalCarbs}g', label: 'CARBS'),
                    const SizedBox(width: AppSpacing.md),
                    _NutritionItem(value: '${totalFat}g', label: 'FAT'),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Servings Adjuster
                Container(
                  height: 64,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Servings',
                          style: TextStyle(
                            color: Color(0xFFD1D5DB),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            fontFamily: "ClashDisplay",
                          ),
                        ),
                      ),
                      _CircleButton(
                        icon: HugeIcons.strokeRoundedMinusSign,
                        onPressed: () {
                          if (_servings > 1) {
                            setState(() => _servings--);
                          }
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '$_servings',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontFamily: "ClashDisplay",
                          ),
                        ),
                      ),
                      _CircleButton(
                        icon: HugeIcons.strokeRoundedPlusSign,
                        onPressed: () {
                          setState(() => _servings++);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Log Button
                SizedBox(
                  width: double.infinity,
                  child: ProActionButton(
                    text: "Add to ${mealTypeConfigs[_selectedMeal]!.title}",
                    fontSize: 16,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                      vertical: AppSpacing.xl,
                    ),
                    onTap: () async {
                      if (!_hasActiveSelection) return;
                      NutritionService.logMeal(
                        mealType: _selectedMeal,
                        food: food,
                        servings: _servings,
                      );

                      if (!mounted) return;

                      Navigator.pop(context);
                      await ActionSuccessToast.show(
                              context: context,
                              imageAsset:
                                  'assets/images/toast/success_food_image.png',
                              title: "Food Logged",
                              message: "Saved to your daily nutrition log!",
                              badgeText:
                                  "${food.name} • ${food.servingSize * _servings}${food.servingUnit}",
                              onClose: () {
                                if (context.mounted) {
                                  context.go(AppRoutes.home, extra: 3);
                                }
                              },
                            );
                            if (!context.mounted) return;
                            context.go(AppRoutes.home, extra: 3);
                            final totalCals = (NutritionService
                                    .todayTotalsNotifier.value['calories'] ??
                                0)
                                .round();
                            if (totalCals >= 2050) {
                              AchievementNotificationService
                                  .notifyCalorieGoalCompleted(
                                context,
                                consumedCalories: totalCals,
                                targetCalories: 2050,
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NutritionItem extends StatelessWidget {
  final String value;
  final String label;

  const _NutritionItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 66,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: "ClashDisplay",
              ),
            ),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.6),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final dynamic icon;
  final VoidCallback onPressed;

  const _CircleButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: HugeIcon(
              icon: icon,
              size: 16,
              color: AppColors.white.withValues(alpha: 0.9),
              strokeWidth: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
