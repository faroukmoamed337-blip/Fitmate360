import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_dashboard_provider.dart';
import '../widgets/workouts_header.dart';
import '../widgets/current_program_card.dart';
import '../widgets/todays_workout_card.dart'; // We'll create this
import '../widgets/workouts_stats_section.dart';
import '../widgets/workouts_streak_section.dart';
import '../widgets/workouts_completed_section.dart';
import '../widgets/workouts_action_buttons.dart';
import '../widgets/body_progress_section.dart';
import '../widgets/workouts_daily_tip.dart';
// import '../widgets/workouts_calendar_section.dart'; // Keeping it commented as the user didn't request Calendar in JSON but it's in the response, let's keep it if needed or just follow the prompt exactly

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutDashboardProvider>().loadWorkoutDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Consumer<WorkoutDashboardProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && !provider.isLoaded) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF1BC7F2)),
              );
            }

            if (provider.hasError && !provider.isLoaded) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage ?? 'An unexpected error occurred.',
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.refreshDashboard(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final data = provider.workoutsData;
            if (data == null) {
              return const SizedBox.shrink();
            }

            return RefreshIndicator(
              color: const Color(0xFF1BC7F2),
              backgroundColor: const Color(0xFF021426),
              onRefresh: () => provider.refreshDashboard(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    // 1. Header
                    const WorkoutsHeader(),
                    const SizedBox(height: 20),

                    // 2. Current Program Card
                    CurrentProgramCard(
                      programs: data.currentPrograms,
                    ),
                    const SizedBox(height: 24),

                    // 3. Today's Workout
                    if (data.todaysWorkout != null) ...[
                      TodaysWorkoutCard(workout: data.todaysWorkout!),
                      const SizedBox(height: 24),
                    ],

                    // 4. Workout Streak
                    if (data.workoutStreak != null) ...[
                      WorkoutsStreakSection(streak: data.workoutStreak!),
                      const SizedBox(height: 24),
                    ],

                    // 5. Selected Day Summary
                    if (data.selectedDaySummary != null) ...[
                      WorkoutsStatsSection(summary: data.selectedDaySummary!),
                      const SizedBox(height: 24),
                    ],

                    // 6. Workouts Completed
                    WorkoutsCompletedSection(
                      completedWorkouts: data.completedWorkouts,
                    ),
                    const SizedBox(height: 20),

                    // 7. Action Buttons
                    const WorkoutsActionButtons(),
                    const SizedBox(height: 24),

                    // 8. Body Progress
                    if (data.bodyProgress != null) ...[
                      BodyProgressSection(progress: data.bodyProgress!),
                      const SizedBox(height: 24),
                    ],

                    // 9. Daily Tip
                    if (data.dailyTip != null) ...[
                      WorkoutsDailyTip(
                        tip: data.dailyTip!,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
