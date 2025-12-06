import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/task.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;
  const EditTaskScreen({Key? key, required this.task}) : super(key: key);

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _pointsController;
  late String _priority;
  late List<String> _selectedDays;
  late Set<String> _selectedChildIds;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _pointsController = TextEditingController(text: widget.task.points.toString());
    _priority = widget.task.priority;
    _selectedDays = List<String>.from(widget.task.days);
    // Support multi-child assignment
    _selectedChildIds = widget.task.childId.isNotEmpty
      ? {widget.task.childId}
      : <String>{};
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final weekDays = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    final children = authService.children;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Task')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Task Title'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pointsController,
                decoration: const InputDecoration(labelText: 'Points'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || int.tryParse(v) == null ? 'Enter valid points' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                items: ['low','medium','high'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => setState(() => _priority = v ?? 'medium'),
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
              const SizedBox(height: 16),
              const Text('Days', style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: weekDays.map((day) => FilterChip(
                  label: Text(day),
                  selected: _selectedDays.contains(day),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedDays.add(day);
                      } else {
                        _selectedDays.remove(day);
                      }
                    });
                  },
                )).toList(),
              ),
              const SizedBox(height: 24),
              const Text('Assign to Children', style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: children.map((c) => FilterChip(
                  label: Text(c.name),
                  selected: _selectedChildIds.contains(c.id),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedChildIds.add(c.id);
                      } else {
                        _selectedChildIds.remove(c.id);
                      }
                    });
                  },
                )).toList(),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add),
                label: const Text('Assign Task to Selected Children'),
                onPressed: () async {
                  if (_selectedChildIds.isNotEmpty) {
                    final updatedTask = widget.task.copyWith(
                      title: _titleController.text.trim(),
                      points: int.tryParse(_pointsController.text) ?? widget.task.points,
                      priority: _priority,
                      days: _selectedDays,
                    );
                    await authService.updateTask(updatedTask, _selectedChildIds.toList());
                    if (!mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Task assigned to selected children!'), backgroundColor: Colors.green),
                    );
                  }
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.delete),
                label: const Text('Remove All Child Assignments'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  setState(() {
                    _selectedChildIds.clear();
                  });
                  final updatedTask = widget.task.copyWith(childId: '');
                  await authService.updateTask(updatedTask, []);
                  if (!mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All child assignments removed!'), backgroundColor: Colors.red),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                child: const Text('Save Changes'),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final updatedTask = widget.task.copyWith(
                      title: _titleController.text.trim(),
                      points: int.tryParse(_pointsController.text) ?? widget.task.points,
                      priority: _priority,
                      days: _selectedDays,
                    );
                    await authService.updateTask(updatedTask, _selectedChildIds.toList());
                    if (!mounted) return;
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Task updated!'), backgroundColor: Colors.green),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
