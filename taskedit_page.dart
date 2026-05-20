import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_try/task_model.dart';
import 'package:flutter_try/tasklist_provider.dart';

class TaskEditPage extends ConsumerStatefulWidget {
  final TaskModel? editingTask;
  const TaskEditPage({super.key, this.editingTask});

  @override
  ConsumerState<TaskEditPage> createState() => _TaskEditPageState();
}

class _TaskEditPageState extends ConsumerState<TaskEditPage> {
  late TextEditingController _taskNameUserController;
  late DateTime _taskDateUser;
  late TimeOfDay _taskTimeUser;

  @override
  void initState() {
    super.initState();
    final editingTask = widget.editingTask;

    if (editingTask != null) {
      _taskNameUserController = TextEditingController(text: editingTask.taskNameModel);
      final editingTaskDateTime = DateTime.parse(editingTask.taskDateTimeIsoModel);
      _taskDateUser = editingTaskDateTime;
      _taskTimeUser = TimeOfDay.fromDateTime(editingTaskDateTime);

    } else {
      _taskNameUserController = TextEditingController(text: '');
      _taskDateUser = DateTime.now();
      _taskTimeUser = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _taskNameUserController.dispose();
    super.dispose();
  }

  DateTime get _taskDateTimeUser {
    return DateTime(
      _taskDateUser.year,
      _taskDateUser.month,
      _taskDateUser.day,
      _taskTimeUser.hour,
      _taskTimeUser.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('タスク入力'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _taskNameUserController,
              decoration: const InputDecoration(
                labelText: 'タスク名',
                hintText: '何をする？',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('日付を設定'),
              subtitle: Text('${_taskDateUser.year}/${_taskDateUser.month}/${_taskDateUser.day}'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _taskDateUser,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  setState(() => _taskDateUser = date);
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('時間を設定'),
              subtitle: Text(_taskTimeUser.format(context)),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _taskTimeUser,
                );
                if (time != null) {
                  setState(() => _taskTimeUser = time);
                }
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_taskNameUserController.text.isEmpty) return;

                  final taskListNotifier = ref.read(taskListProvider.notifier);

                  if (widget.editingTask != null) {
                    taskListNotifier.updateTask(
                      widget.editingTask!.taskIdModel,
                      _taskNameUserController.text,
                      _taskDateTimeUser,
                    );
                  } else {
                    taskListNotifier.addTask(
                      _taskNameUserController.text,
                      _taskDateTimeUser,
                    );
                  }
                  context.pop();
                },
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}