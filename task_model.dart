import 'dart:convert';

class TaskModel {
  final String taskIdModel;
  final String taskNameModel;
  final String taskDateTimeIsoModel;

  TaskModel({
    required this.taskIdModel,
    required this.taskNameModel,
    required this.taskDateTimeIsoModel,
  });

  Map<String, dynamic> toMap() {
    return {
      'taskIdModel': taskIdModel,
      'taskNameModel': taskNameModel,
      'taskDateTimeIsoModel': taskDateTimeIsoModel,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      taskIdModel: map['taskIdModel'] ?? '',
      taskNameModel: map['taskNameModel'] ?? '',
      taskDateTimeIsoModel: map['taskDateTimeIsoModel'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory TaskModel.fromJson(String source) => TaskModel.fromMap(json.decode(source));
}
