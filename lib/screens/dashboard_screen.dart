import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../models/child.dart';
import '../widgets/animated_hero_header.dart';
import 'add_child_screen.dart';
import 'assign_task_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'reports_screen.dart';
import 'tasks_screen.dart';
import 'edit_task_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthService>(context, listen: false).loadChildren();
    });
  }

  List<Widget> get _screens => [
        _buildChildrenTab(),
        const ReportsScreen(),
        const TasksScreen(),
        const SettingsScreen(),
      ];

  Future<void> _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.logout();
    
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.child_care),
            label: 'Children',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Children'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      extendBodyBehindAppBar: false,
      body: Consumer<AuthService>(
        builder: (context, authService, child) {
          if (authService.currentParent == null) {
            return const Center(child: Text('Please login'));
          }

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // Animated Hero Header
              AnimatedHeroHeader(
                title: authService.currentParent!.name,
                subtitle: '${authService.children.length} ${authService.children.length == 1 ? 'Child' : 'Children'} registered',
                icon: Icons.child_care,
                primaryColor: Theme.of(context).primaryColor,
                secondaryColor: Theme.of(context).primaryColor.withOpacity(0.6),
              ),

              // Children List
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Children',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (authService.children.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.blue.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tap to assign tasks • Long press & drag to reorder • Swipe left to delete',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Missed Tasks for Each Child
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ExpansionTile(
                    title: const Text('Missed Tasks (Last Week)', style: TextStyle(fontWeight: FontWeight.bold)),
                    children: authService.children.map((child) {
                      final missed = authService.getMissedTasksForChildLastWeek(child.id);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(child.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ...missed.entries.map((entry) {
                              final day = entry.key;
                              final tasks = entry.value;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('  $day:', style: const TextStyle(fontWeight: FontWeight.w500)),
                                  if (tasks.isEmpty)
                                    const Text('    No missed tasks', style: TextStyle(color: Colors.grey))
                                  else
                                    ...tasks.map((task) => Text('    • ${task.title}', style: const TextStyle(color: Colors.redAccent))),
                                ],
                              );
                            }).toList(),
                            const Divider(),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: authService.children.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.family_restroom,
                              size: 80,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No children added yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap the + button to add a child',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: List.generate(authService.children.length, (index) {
                          final child = authService.children[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              onTap: () {
                                _showTaskOptions(context, child);
                              },
                              contentPadding: const EdgeInsets.all(16),
                              leading: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.drag_handle,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(width: 12),
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.2),
                                    child: Text(
                                      child.name[0].toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              title: Text(
                                child.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('Age: ${child.age} years'),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Added: ${DateFormat('MMM dd, yyyy').format(child.dateAdded)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.task_alt,
                                        color: Theme.of(context).primaryColor,
                                        size: 24,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Assign Task',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Theme.of(context).primaryColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.lock_reset, color: Colors.purple),
                                    tooltip: 'Change Password',
                                    onPressed: () {
                                      _showChangePasswordDialog(context, child);
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      child.isEnabled ? Icons.lock_open : Icons.lock,
                                      color: child.isEnabled ? Colors.green : Colors.grey,
                                    ),
                                    tooltip: child.isEnabled ? 'Disable Login' : 'Enable Login',
                                    onPressed: () {
                                      _toggleChildEnabled(context, child);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.refresh, color: Colors.orange),
                                    tooltip: 'Reset Points',
                                    onPressed: () {
                                      _confirmResetChildPoints(context, child);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    tooltip: 'Delete Child',
                                    onPressed: () {
                                      _confirmDeleteChild(context, child);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddChildScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Child'),
      ),
    );
  }

  void _showTaskOptions(BuildContext context, Child child) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final childTasks = authService.getTasksForChild(child.id);
    
      final taskCategories = [
        {
          'title': 'Study',
          'icon': Icons.menu_book,
          'color': Colors.blue,
          'description': 'Academic tasks',
        },
        {
          'title': 'Exercise',
          'icon': Icons.fitness_center,
          'color': Colors.green,
          'description': 'Physical activities',
        },
        {
          'title': 'Vocabulary',
          'icon': Icons.text_fields,
          'color': Colors.orange,
          'description': 'Word learning',
        },
        {
          'title': 'Learning',
          'icon': Icons.school,
          'color': Colors.purple,
          'description': 'General learning',
        },
        {
          'title': 'Reading',
          'icon': Icons.book,
          'color': Colors.teal,
          'description': 'Reading time',
        },
        {
          'title': 'Homework',
          'icon': Icons.assignment,
          'color': Colors.red,
          'description': 'School assignments',
        },
        {
          'title': 'Creative Activity',
          'icon': Icons.palette,
          'color': Colors.pink,
          'description': 'Arts and crafts',
        },
        {
          'title': 'Life Skills',
          'icon': Icons.handyman,
          'color': Colors.brown,
          'description': 'Practical skills',
        },
      ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                    child: Text(
                      child.name[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assign Task to',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          child.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a task category',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              
              // Task Categories Grid
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: taskCategories.length,
                      itemBuilder: (context, index) {
                        final category = taskCategories[index];
                        return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AssignTaskScreen(
                                category: category['title'] as String,
                                categoryTitle: category['title'] as String,
                                categoryColor: category['color'] as Color,
                                categoryIcon: category['icon'] as IconData,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: (category['color'] as Color).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  category['icon'] as IconData,
                                  color: category['color'] as Color,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                category['title'] as String,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                category['description'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                // Assigned Tasks Section
                if (childTasks.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.assignment_turned_in,
                        size: 20,
                        color: Colors.green.shade700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Assigned Tasks (${childTasks.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...childTasks.map((task) {
                    final categoryColor = taskCategories
                        .firstWhere(
                          (cat) => cat['title'] == task.category,
                          orElse: () => taskCategories[0],
                        )['color'] as Color;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: 1,
                      child: ListTile(
                        dense: true,
                        leading: Checkbox(
                          value: task.isCompleted,
                          onChanged: (value) {
                            authService.toggleTaskCompletion(task.id, 'parent');
                          },
                          activeColor: categoryColor,
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 14,
                            decoration: task.isCompleted 
                                ? TextDecoration.lineThrough 
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          '${task.category} • ${task.days.join(", ")}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              color: Colors.blue,
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EditTaskScreen(task: task),
                                  ),
                                );
                                setState(() {}); // Refresh after edit
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, size: 20),
                              color: Colors.red,
                              onPressed: () {
                                authService.deleteTask(task.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Task deleted'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmResetChildPoints(BuildContext context, Child child) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Points'),
        content: Text('Are you sure you want to reset all points for ${child.name}? This will mark all their tasks as incomplete.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.resetChildPoints(child.id);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Points reset for ${child.name}'),
                  backgroundColor: Colors.green,
                ),
              );
              setState(() {}); // Refresh the UI
            },
            child: const Text('Reset', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, Child child) {
    final passwordController = TextEditingController(text: child.password ?? '');
    bool obscurePassword = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Change Password for ${child.name}'),
          content: TextField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: 'New Password',
              hintText: 'Leave empty to remove password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setDialogState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final authService = Provider.of<AuthService>(context, listen: false);
                final newPassword = passwordController.text.trim();
                await authService.updateChildPassword(
                  child.id,
                  newPassword.isEmpty ? null : newPassword,
                );
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newPassword.isEmpty
                          ? 'Password removed for ${child.name}'
                          : 'Password updated for ${child.name}',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
                setState(() {}); // Refresh the UI
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleChildEnabled(BuildContext context, Child child) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${child.isEnabled ? 'Disable' : 'Enable'} Login'),
        content: Text(
          child.isEnabled
              ? 'Disable login for ${child.name}? They won\'t be able to access their account.'
              : 'Enable login for ${child.name}? They will be able to access their account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.toggleChildEnabled(child.id, !child.isEnabled);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${child.name} login ${child.isEnabled ? 'disabled' : 'enabled'}',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
              setState(() {}); // Refresh the UI
            },
            child: Text(
              child.isEnabled ? 'Disable' : 'Enable',
              style: TextStyle(
                color: child.isEnabled ? Colors.red : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteChild(BuildContext context, Child child) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Child'),
        content: Text('Are you sure you want to delete ${child.name}? This will also delete all their tasks.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.deleteChild(child.id);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${child.name} has been deleted'),
                  backgroundColor: Colors.green,
                ),
              );
              setState(() {}); // Refresh the UI
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
