import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/workout_player_provider.dart';

class WorkoutLauncher {
  static Future<void> launch(
    BuildContext context, [
    int? userProgramDayId,
    int? workoutId,
  ]) async {
    debugPrint('Launch requested for userProgramDayId=$userProgramDayId, workoutId=$workoutId');
    final provider = context.read<WorkoutPlayerProvider>();
    
    BuildContext? dialogContext;
    bool isDialogShowing = true;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        dialogContext = ctx;
        return const Center(child: CircularProgressIndicator());
      },
    ).then((_) {
      isDialogShowing = false;
    });

    // First try to restore an active session if one exists (only if userProgramDayId is provided)
    bool restored = false;
    if (userProgramDayId != null) {
      restored = await provider.tryRestoreSession(userProgramDayId);
    }
    debugPrint('Restore result: $restored');
    
    // If no session to restore, start a new one
    if (!restored) {
      debugPrint('Calling startWorkout fallback');
      await provider.startWorkout(
        userProgramDayId: userProgramDayId,
        workoutId: workoutId,
      );
    }

    debugPrint('Before dismiss loading');
    if (isDialogShowing && dialogContext != null && dialogContext!.mounted) {
      Navigator.pop(dialogContext!);
    }
    debugPrint('After dismiss loading');

    if (!context.mounted) return;

    debugPrint('Before navigation');
    if (provider.status == WorkoutPlayerStatus.active) {
      debugPrint('➡️ Navigation to WorkoutPlayerScreen');
      context.push('/workout-player');
      debugPrint('After navigation');
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }
}
