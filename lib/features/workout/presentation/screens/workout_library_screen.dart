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
      backgroundColor: const Color(0xFF0F0E17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.white,
            size: 20,
          ),
        ),
        title: const Text(
          'WORKOUT LIBRARY',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'ClashDisplay',
            letterSpacing: 0.8,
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
                      ? AppColors.purpleBright
                      : Colors.white70,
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
                  color: const Color(0xFF191823),
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search workouts, exercises, muscles...',
                    hintStyle:
                        const TextStyle(color: Colors.white38, fontSize: 13.5),
                    prefixIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedSearch01,
                      size: 18,
                      color: Colors.white54,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.white54, size: 18),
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
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purpleBright,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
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
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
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
                            ? AppColors.purpleBright
                            : const Color(0xFF191823),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.purpleBright
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 12.5,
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
                            ? Colors.white12
                            : Colors.white.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: Border.all(
                          color: isSelected ? Colors.white38 : Colors.transparent,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          diff == 'All' ? 'All Levels' : diff,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontSize: 11,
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
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF16151F),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppColors.purpleBright.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                      color: AppColors.purpleBright.withValues(alpha: 0.5)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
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
                          ? Colors.white12
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white38
                            : Colors.transparent,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        equip,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white60,
                          fontSize: 11,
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
                color: const Color(0xFF191823),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: const Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedDumbbell01,
                  size: 30,
                  color: Colors.white38,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.purpleBright),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
              child: const Text(
                'Reset Filters',
                style: TextStyle(
                  color: AppColors.purpleBright,
                  fontWeight: FontWeight.w600,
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.purpleBright,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.sm),
                                ),
                                child: Text(
                                  program.category,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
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
                                      color: Colors.white.withValues(alpha: 0.1)),
                                ),
                                child: Text(
                                  program.difficulty,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                                            ? AppColors.purpleBright
                                            : Colors.white24),
                                  ),
                                  child: Center(
                                    child: HugeIcon(
                                      icon: isBookmarked
                                          ? HugeIcons.strokeRoundedBookmark02
                                          : HugeIcons.strokeRoundedBookmark01,
                                      size: 18,
                                      color: isBookmarked
                                          ? AppColors.purpleBright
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
        color: const Color(0xFF191823),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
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
                    width: 70,
                    height: 70,
                    color: const Color(0xFF13121B),
                    child: Image.asset(
                      exercise.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedDumbbell01,
                          size: 28,
                          color: AppColors.purpleBright,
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
                        style: const TextStyle(
                          color: Colors.white,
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
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.purpleBright.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              exercise.primaryMuscle,
                              style: const TextStyle(
                                color: AppColors.purpleBright,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            exercise.equipment,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Form Demo Pill Button
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Demo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios,
                          size: 10, color: Colors.white70),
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
            Text(
              value,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                fontFamily: "ClashDisplay",
              ),
            ),
          ],
        ),
        Text(
          label,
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
