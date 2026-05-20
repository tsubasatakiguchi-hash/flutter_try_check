import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:flutter_try/task_model.dart';
import 'package:flutter_try/presentdatetime_provider.dart';
import 'package:flutter_try/tasklist_provider.dart';
import 'package:flutter_try/diffduration_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  String _formatDuration(Duration duration) {
    final isOver = duration.isNegative;
    final absDuration = duration.abs();
    
    final days = absDuration.inDays;
    final hours = absDuration.inHours % 24;
    final minutes = absDuration.inMinutes % 60;
    final seconds = absDuration.inSeconds % 60;

    if (isOver) {
      return "目標時刻を $days日 $hours時間 $minutes分 $seconds秒 超過";
    }
    return "あと $days日 $hours時間 $minutes分 $seconds秒";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentDateTimeAsync = ref.watch(presentDateTimeProvider);
    final tasks = ref.watch(taskListProvider);
    final diffDateTimes = ref.watch(diffDurationProvider);
    final now = presentDateTimeAsync.asData?.value ?? DateTime.now();//足した

    TaskModel? nearestTask;

      if (tasks.isNotEmpty) {
        final futureTasks = tasks
          .where((t) => DateTime.parse(t.taskDateTimeIsoModel).isAfter(now))
          .toList();
    
      if (futureTasks.isNotEmpty) {
        nearestTask = futureTasks.first;
      }
    }//ここまで足した

    Duration? currentDiffDuration;
    if (nearestTask != null) {
      currentDiffDuration = diffDateTimes[nearestTask.taskIdModel];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ホームページ'),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          
          children: [
            SizedBox(
            width: double.infinity,
            child: presentDateTimeAsync.when(
              data: (presentDateTime) => Text(
                DateFormat('MM/dd HH:mm:ss').format(presentDateTime),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (err, stack) => Center(
                child: Text('Error: $err'),
              ),
            ),
            ),
            
            const SizedBox(height: 40),

            if (nearestTask != null) ...[
              Text(
                '次の目標: ${nearestTask.taskNameModel}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              Text(
                '設定時刻: ${DateFormat('yyyy/MM/dd HH:mm').format(DateTime.parse(nearestTask.taskDateTimeIsoModel))}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              if (currentDiffDuration != null)
                Text(
                  _formatDuration(currentDiffDuration),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: currentDiffDuration.isNegative ? Colors.red : Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
            ] else ...[
              Text(
                '目標：未設定',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white38,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}