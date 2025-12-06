import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/task.dart';
import '../models/child.dart';

class ChildTaskReviewScreen extends StatelessWidget {
  final Child child;
  const ChildTaskReviewScreen({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final now = DateTime.now();
    final lastWeekDays = List.generate(7, (i) {
      final day = now.subtract(Duration(days: i));
      return day;
    });

    // Get missed tasks for each day
    Map<String, List<Task>> missedTasksByDay = {};
    for (var date in lastWeekDays) {
      final dayName = _weekdayName(date.weekday);
      final tasksForDay = authService.tasks.where((task) =>
        task.childId == child.id &&
        task.days.contains(dayName) &&
        !(task.completionStatus[dayName] ?? false)
      ).toList();
      missedTasksByDay[dayName] = tasksForDay;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Missed Tasks - Last 7 Days')),
      body: ListView.builder(
        itemCount: lastWeekDays.length,
        itemBuilder: (context, i) {
          final date = lastWeekDays[i];
          final dayName = _weekdayName(date.weekday);
          final missedTasks = missedTasksByDay[dayName] ?? [];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ExpansionTile(
              title: Text('$dayName (${_formatDate(date)})'),
              children: missedTasks.isEmpty
                ? [const ListTile(title: Text('No missed tasks!'))]
                : missedTasks.map((task) => ListTile(
                    title: Text(task.title),
                    subtitle: Text('Category: ${task.category} | Points: ${task.points}'),
                  )).toList(),
            ),
          );
        },
      ),
    );
  }

  String _weekdayName(int weekday) {
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[(weekday - 1) % 7];
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
