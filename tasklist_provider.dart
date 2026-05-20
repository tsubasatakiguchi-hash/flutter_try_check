import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_try/task_model.dart';

final taskListProvider = NotifierProvider<TaskListNotifier, List<TaskModel>>(() {
  return TaskListNotifier();
});

class TaskListNotifier extends Notifier<List<TaskModel>> {
  static const _storageKey = 'saved_task_list';
  
  @override
  List<TaskModel> build() {
    _loadTasks();
    return [];
  }

  Future<void> _saveTasks(List<TaskModel> taskList) async {
    final prefs = await SharedPreferences.getInstance();
  
    final jsonList = taskList.map((task) => task.toJson()).toList();
  
    await prefs.setStringList(_storageKey, jsonList);
  }

  
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_storageKey);

    if (jsonList != null) {

      final loadedTasks = jsonList.map((jsonStr) => TaskModel.fromJson(jsonStr)).toList();
    
      state = _sortTaskList(loadedTasks);
    }
  }

  List<TaskModel> _sortTaskList(List<TaskModel> taskList) {
    final sortedTaskList = List<TaskModel>.from(taskList);
    sortedTaskList.sort((a, b) => DateTime.parse(a.taskDateTimeIsoModel).compareTo(DateTime.parse(b.taskDateTimeIsoModel)));
    return sortedTaskList;
  }

  void addTask(String taskNameUser, DateTime taskDateTimeUser) {
    final newtask = TaskModel(
      taskIdModel: DateTime.now().toIso8601String(),
      taskNameModel: taskNameUser,
      taskDateTimeIsoModel: taskDateTimeUser.toIso8601String(),
    );

     state = _sortTaskList([...state, newtask]);
     _saveTasks(state);
  }

  void updateTask(String taskIdUser, String taskNameUser, DateTime taskDateTimeUser) {
    state = _sortTaskList([
      for (final task in state)
        if (task.taskIdModel == taskIdUser)
          TaskModel(
            taskIdModel: taskIdUser,
            taskNameModel: taskNameUser,
            taskDateTimeIsoModel: taskDateTimeUser.toIso8601String(),
          )
        else
          task
    ]);
    _saveTasks(state);
  }

  void deleteTask(String taskIdUser) {
    state = _sortTaskList(state.where((task) => task.taskIdModel != taskIdUser).toList());
    _saveTasks(state);
  }
}
