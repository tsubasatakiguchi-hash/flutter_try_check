import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_try/presentdatetime_provider.dart';
import 'package:flutter_try/tasklist_provider.dart';

final diffDurationProvider = Provider<Map<String, Duration>>((ref) {

  final presentDateTimeAsync = ref.watch(presentDateTimeProvider);
  final presentDateTime = presentDateTimeAsync.value;

  final taskList = ref.watch(taskListProvider);
  
  if (presentDateTime == null || taskList.isEmpty) {
    return {};
  }

  final Map<String, Duration> durationMap = {};

  for (final task in taskList) {
    final taskDateTime = DateTime.parse(task.taskDateTimeIsoModel);
    
    final diffDuration = taskDateTime.difference(presentDateTime);
    
    durationMap[task.taskIdModel] = diffDuration;
  }

  return durationMap;
});