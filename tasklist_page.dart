import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:flutter_try/task_model.dart';
import 'package:flutter_try/tasklist_provider.dart';
import 'package:flutter_try/diffduration_provider.dart';

class TaskListPage extends ConsumerWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskList = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('タスク一覧'),
      ),

      body: ListView.builder(
        itemCount: taskList.length,
        itemBuilder: (context, index) {
          return TaskListItem(task: taskList[index]);
        },
      ),
    );
  }
}

class TaskListItem extends ConsumerStatefulWidget {
  final TaskModel task;
  const TaskListItem({super.key, required this.task});

  @override
  ConsumerState<TaskListItem> createState() => _TaskListItemState();
}

class _TaskListItemState extends ConsumerState<TaskListItem> {
  final _popupMenuKey = GlobalKey<PopupMenuButtonState<String>>();

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final diffDuration = ref.watch(diffDurationProvider)[task.taskIdModel] ?? Duration.zero;
    final absdiffDuration = diffDuration.abs();

    return ListTile(
      onTap: () {
      _popupMenuKey.currentState?.showButtonMenu();
      },
      title: Text(task.taskNameModel),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat('yyyy/MM/dd HH:mm').format(DateTime.parse(task.taskDateTimeIsoModel))),
          Text(
            '${diffDuration.isNegative ?"超過" :"残り時間"}:${absdiffDuration.inDays}日 ${absdiffDuration.inHours % 24}時間 ${absdiffDuration.inMinutes % 60}分 ${absdiffDuration.inSeconds % 60}秒',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: diffDuration.isNegative ?Colors.red :null,
            ),
          )
        ],
      ),

      trailing: PopupMenuButton<String>(
        key: _popupMenuKey,
        position: PopupMenuPosition.under,
        onSelected: (String value) {
          if (value == 'delete') {
            ref.read(taskListProvider.notifier).deleteTask(task.taskIdModel);
          } else if (value == 'edit') {
            context.push('/edit', extra: task);
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'delete',
            child: ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('削除', style: TextStyle(color: Colors.red)),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuItem(
            value: 'edit',
            child: ListTile(
              leading: Icon(Icons.edit),
              title: Text('編集'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
        child: const Icon(Icons.more_vert),
      ),
    );
  }
}
