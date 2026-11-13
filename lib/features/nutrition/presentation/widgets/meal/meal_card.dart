import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/nutrition/data/meal_type_config.dart';
import 'package:fitnessapp/features/nutrition/models/food_model.dart';
import 'package:fitnessapp/features/nutrition/models/meal_type.dart';
import 'package:fitnessapp/features/nutrition/presentation/widgets/meal/meal_food_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class MealCard extends StatefulWidget {
  final MealType type;
  final String consumedCalories;
  final String totalCalories;
  final List<FoodModel> foods;

  const MealCard({
    super.key,
    this.type = MealType.breakfast,
    required this.consumedCalories,
    required this.totalCalories,
    required this.foods,
  });

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final config = mealTypeConfigs[widget.type]!;
    final visibleFoods = _isExpanded
        ? widget.foods
        : widget.foods.take(2).toList();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.smd,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          config.icon,
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                            AppColors.black.withValues(alpha: 0.6),
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          config.title.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDarkMuted,
                          ),
                        ),
                      ],
                    ),

                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${widget.consumedCalories}/',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                          TextSpan(
                            text: widget.totalCalories,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                          TextSpan(
                            text: ' Cal',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                              fontFamily: 'ClashDisplay',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () {
                    context.push(AppRoutes.addFood, extra: widget.type);
                  },
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedPlusSign,
                    size: 13,
                    strokeWidth: 3,
                    color: Color(0xFF2563EB),
                  ),

                  label: Text(
                    "Add food",
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: AppSpacing.smd,
                      horizontal: AppSpacing.lg,
                    ),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide(color: Color(0xFFDBEAFE), width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(color: AppColors.surfaceLighter),
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                if (widget.foods.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Row(
                      children: [
                        Text(
                          'No ${config.title.toLowerCase()} logged yet',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...visibleFoods.asMap().entries.map((entry) {
                    final food = entry.value;
                    return Column(children: [MealFoodItem(food: food)]);
                  }),

                if (widget.foods.length > 2) ...[
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Text(
                            _isExpanded
                                ? 'Show less'
                                : '+${widget.foods.length - 2} more',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
