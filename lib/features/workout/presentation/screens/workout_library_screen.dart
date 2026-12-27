import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/create_routine_sheet.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/trainer/services/coach_studio_service.dart';
import 'package:fitnessapp/features/workout/models/exercise_progression.dart';
import 'package:fitnessapp/features/workout/models/workout_exercise.dart';
import 'package:fitnessapp/features/workout/models/workout_program.dart';
import 'package:fitnessapp/features/workout/presentation/widgets/exercise_detail_modal.dart';
import 'package:fitnessapp/features/workout/services/progressive_overload_service.dart';
import 'package:fitnessapp/features/workout/services/workout_library_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class WorkoutLibraryScreen extends StatefulWidget {
  const WorkoutLibraryScreen({super.key});

  @override
  State<WorkoutLibraryScreen> createState() => _WorkoutLibraryScreenState();
}

class _WorkoutLibraryScreenState extends State<WorkoutLibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  String _selectedDifficulty = 'All';
  String _selectedEquipment = 'All';
  bool _onlyBookmarked = false;

  final List<String> _categories = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'HIIT',
  ];

  final List<String> _difficulties = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  final List<String> _equipmentList = [
    'All',
    'Barbell',
    'Dumbbells',
    'Cable',
    'Machine',
    'Bodyweight',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
        title: const Text(
          'Workout Library',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
          ),
        ),
        centerTitle: true,
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: WorkoutLibraryService.bookmarkedIdsNotifier,
            builder: (context, bookmarked, _) {
              return IconButton(
                onPressed: () {
                  setState(() {
                    _onlyBookmarked = !_onlyBookmarked;
                  });
                },
                icon: HugeIcon(
                  icon: _onlyBookmarked
                      ? HugeIcons.strokeRoundedBookmark02
                      : HugeIcons.strokeRoundedBookmark01,
                  size: 22,
                  color: _onlyBookmarked
                      ? const Color(0xFF7C3AED)
                      : AppColors.textMuted,
                ),
                tooltip: _onlyBookmarked ? 'Show All' : 'Show Bookmarked',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xs,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: const Color(0xFFEAE7EF)),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontFamily: 'Satoshi',
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search workouts, exercises, muscles...',
                    hintStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      fontFamily: 'Satoshi',
                    ),
                    prefixIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Quick Start Empty Workout & Create Custom Routine
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push(
                          AppRoutes.workoutSession,
                          extra: {
                            'workoutTitle': 'Quick Workout',
                            'exercises': const <WorkoutExercise>[],
                          },
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 17),
                      label: const Text(
                        'Start Empty',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Satoshi',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF111111),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final created = await CreateRoutineSheet.show(context);
                        if (created != null && mounted) {
                          setState(() {});
                        }
                      },
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text(
                        'Create Routine',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Satoshi',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFEAE7EF)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Category Filter Pills
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFFEAE7EF),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textMuted,
                            fontSize: 12.5,
                            fontFamily: 'Satoshi',
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Difficulty Filter Pills
            SizedBox(
              height: 28,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                scrollDirection: Axis.horizontal,
                itemCount: _difficulties.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final diff = _difficulties[index];
                  final isSelected = _selectedDifficulty == diff;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDifficulty = diff;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFF3E8FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF7C3AED)
                              : const Color(0xFFEAE7EF),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          diff == 'All' ? 'All Levels' : diff,
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFF5B21B6)
                                : AppColors.textMuted,
                            fontSize: 11,
                            fontFamily: 'Satoshi',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Tab Bar (Programs vs Exercises Directory)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEBF2),
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'Workout Programs'),
                  Tab(text: 'Exercise Directory'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildProgramsTab(),
                  _buildExercisesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== PROGRAMS TAB =====================

  Widget _buildProgramsTab() {
    final programs = WorkoutLibraryService.searchPrograms(
      query: _searchController.text,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      onlyBookmarked: _onlyBookmarked,
    );

    if (programs.isEmpty) {
      return _buildEmptyState(
        'No workouts found matching your filter.',
        onReset: () {
          setState(() {
            _selectedCategory = 'All';
            _selectedDifficulty = 'All';
            _onlyBookmarked = false;
            _searchController.clear();
          });
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: programs.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final program = programs[index];
        return _WorkoutProgramCard(
          program: program,
          onTap: () {
            context.push(AppRoutes.workoutDetails, extra: program);
          },
        );
      },
    );
  }

  // ===================== EXERCISES TAB =====================

  Widget _buildExercisesTab() {
    final exercises = WorkoutLibraryService.searchExercises(
      query: _searchController.text,
      category: _selectedCategory,
      equipment: _selectedEquipment,
    );

    if (exercises.isEmpty) {
      return _buildEmptyState(
        'No exercises found matching your search.',
        onReset: () {
          setState(() {
            _selectedCategory = 'All';
            _selectedEquipment = 'All';
            _searchController.clear();
          });
        },
      );
    }

    return Column(
      children: [
        // Equipment Sub-filter pills
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _equipmentList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final equip = _equipmentList[index];
                final isSelected = _selectedEquipment == equip;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedEquipment = equip;
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF3E8FF)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : const Color(0xFFEAE7EF),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        equip,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF5B21B6)
                              : AppColors.textMuted,
                          fontSize: 11,
                          fontFamily: 'Satoshi',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.xl),
            itemCount: exercises.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final ex = exercises[index];
              return _ExerciseDirectoryCard(
                exercise: ex,
                onTap: () {
                  ExerciseDetailModal.show(context, ex);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, {required VoidCallback onReset}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEAE7EF)),
              ),
              child: const Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedDumbbell01,
                  size: 30,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13.5,
                fontFamily: 'Satoshi',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF7C3AED)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
              child: const Text(
                'Reset Filters',
                style: TextStyle(
                  color: Color(0xFF7C3AED),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Satoshi',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== PROGRAM CARD =====================

class _WorkoutProgramCard extends StatelessWidget {
  final WorkoutProgram program;
  final VoidCallback onTap;

  const _WorkoutProgramCard({
    required this.program,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: WorkoutLibraryService.bookmarkedIdsNotifier,
      builder: (context, bookmarked, _) {
        final isBookmarked = bookmarked.contains(program.id);

        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            height: 250,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Stack(
              children: [
                // Banner Image
                Positioned.fill(
                  child: Image.asset(
                    program.imageBanner,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      'assets/images/workout/workout_library_card_image.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Gradient Overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          Colors.black.withValues(alpha: 0.85),
                          Colors.black,
                        ],
                        stops: const [0.0, 0.65, 1.0],
                      ),
                    ),
                  ),
                ),

                // Card Details
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Chip & Bookmark Button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C3AED),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.sm),
                                  ),
                                  child: Text(
                                    program.category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.sm),
                                    border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.15)),
                                  ),
                                  child: Text(
                                    program.difficulty,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  await CoachStudioService.addProgramToUpcoming(program);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Added "${program.title}" to Upcoming Plans!'),
                                        backgroundColor: const Color(0xFF10B981),
                                        behavior: SnackBarBehavior.floating,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.playlist_add_rounded, size: 16, color: Colors.white),
                                      SizedBox(width: 4),
                                      Text(
                                        'Add',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          fontFamily: 'ClashDisplay',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  WorkoutLibraryService.toggleBookmark(program.id);
                                },
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withValues(alpha: 0.5),
                                    border: Border.all(
                                        color: isBookmarked
                                            ? const Color(0xFF7C3AED)
                                            : Colors.white24),
                                  ),
                                  child: Center(
                                    child: HugeIcon(
                                      icon: isBookmarked
                                          ? HugeIcons.strokeRoundedBookmark02
                                          : HugeIcons.strokeRoundedBookmark01,
                                      size: 18,
                                      color: isBookmarked
                                          ? const Color(0xFF7C3AED)
                                          : AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Title & Subtitle
                      Text(
                        program.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: "ClashDisplay",
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        program.subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _StatItem(
                              icon: "assets/icons/squat.svg",
                              value: '${program.exercises.length}',
                              label: "Workouts",
                            ),
                          ),
                          Expanded(
                            child: _StatItem(
                              icon: "assets/icons/clock.svg",
                              value: '${program.durationMinutes}',
                              label: "min",
                            ),
                          ),
                          Expanded(
                            child: _StatItem(
                              icon: "assets/icons/fire.svg",
                              value: '${program.estimatedCalories}',
                              label: "Kcal",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ===================== EXERCISE DIRECTORY CARD =====================

class _ExerciseDirectoryCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final VoidCallback onTap;

  const _ExerciseDirectoryCard({
    required this.exercise,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFEAE7EF)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Exercise Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Container(
                    width: 68,
                    height: 68,
                    color: const Color(0xFFF3F1F7),
                    child: Image.asset(
                      exercise.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedDumbbell01,
                          size: 26,
                          color: Color(0xFF7C3AED),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              exercise.primaryMuscle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF6D28D9),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              exercise.equipment,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontFamily: 'Satoshi',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ValueListenableBuilder<Map<String, ExerciseProgression>>(
                        valueListenable: ProgressiveOverloadService.progressionsNotifier,
                        builder: (context, _, _) {
                          final hasOverride = ProgressiveOverloadService.hasCustomTarget(exercise.title);
                          final prog = hasOverride
                              ? ProgressiveOverloadService.getProgression(exercise.title)
                              : null;
                          final displaySets = (prog != null && prog.currentSets > 0)
                              ? 'Set 1/${prog.currentSets}'
                              : exercise.sets;
                          final displayReps = (prog != null && prog.currentReps > 0)
                              ? '${prog.currentReps} Reps'
                              : exercise.reps;
                          final displayWeight = (prog != null && prog.currentWeight > 0)
                              ? '${prog.currentWeight % 1 == 0 ? prog.currentWeight.toInt() : prog.currentWeight} kg'
                              : exercise.recommendedWeight;
                          return Text(
                            '$displaySets  •  $displayReps  •  $displayWeight',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontFamily: 'Satoshi',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Form Demo Pill Button
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F1F7),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Demo',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Satoshi',
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios,
                          size: 10, color: AppColors.textMuted),
                    ],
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

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 14, height: 14),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: "ClashDisplay",
                ),
              ),
            ),
          ],
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white60,
            fontWeight: FontWeight.w400,
            fontSize: 12,
            fontFamily: "ClashDisplay",
          ),
        ),
      ],
    );
  }
}
