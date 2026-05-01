import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'login_screen.dart'; // To navigate back on logout

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  List<ParseObject> tasks = [];
  bool isLoading = true;
  ParseUser? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserAndTasks();
  }

  // --- READ: Fetch user and their specific tasks ---
  Future<void> _loadUserAndTasks() async {
    setState(() => isLoading = true);
    currentUser = await ParseUser.currentUser() as ParseUser?;
    
    if (currentUser != null) {
      QueryBuilder<ParseObject> queryTodo = QueryBuilder<ParseObject>(ParseObject('Task'))
        ..whereEqualTo('user', currentUser) // ONLY get this user's tasks
        ..orderByDescending('createdAt'); // Newest first

      final ParseResponse apiResponse = await queryTodo.query();

      if (apiResponse.success && apiResponse.results != null) {
        setState(() {
          tasks = apiResponse.results as List<ParseObject>;
        });
      } else {
        setState(() {
          tasks = []; // Empty list if no tasks found
        });
      }
    }
    setState(() => isLoading = false);
  }

  // --- CREATE / UPDATE: Show Dialog ---
  void _showTaskDialog({ParseObject? existingTask}) {
    final titleController = TextEditingController(text: existingTask?.get<String>('title') ?? '');
    final descController = TextEditingController(text: existingTask?.get<String>('description') ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existingTask == null ? 'New Task' : 'Edit Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;

              setState(() => isLoading = true); 

              // Fetch the user EXACTLY when saving to guarantee it isn't null
              final freshUser = await ParseUser.currentUser() as ParseUser?;
              if (freshUser == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Session error. Please log out and back in.")));
                return;
              }

              final task = existingTask ?? ParseObject('Task');
              
              task.set<String>('title', titleController.text.trim());
              task.set<String>('description', descController.text.trim());
              
              if (existingTask == null) {
                task.set<bool>('isCompleted', false);
                // Use the fresh user for the pointer!
                task.set('user', freshUser); 
              }

              var response = await task.save(); 

              if (mounted) {
                if (response.success) {
                  Navigator.pop(context); 
                  _loadUserAndTasks(); 
                } else {
                  setState(() => isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("DB Error: ${response.error!.message}"),
                    backgroundColor: Colors.red,
                  ));
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- DELETE ---
  Future<void> _deleteTask(ParseObject task) async {
    setState(() => isLoading = true);
    await task.delete();
    _loadUserAndTasks(); // Refresh the list
  }

  // --- UPDATE: Toggle Completion Status ---
  Future<void> _toggleCompletion(ParseObject task, bool? value) async {
    if (value == null) return;
    setState(() => isLoading = true);
    task.set<bool>('isCompleted', value);
    await task.save();
    _loadUserAndTasks(); // Refresh the list
  }

  // --- SECURE LOGOUT ---
  Future<void> _logout() async {
    if (currentUser != null) {
      await currentUser!.logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? const Center(child: Text("No tasks yet. Add one!"))
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final title = task.get<String>('title') ?? 'No Title';
                    final desc = task.get<String>('description') ?? '';
                    final isCompleted = task.get<bool>('isCompleted') ?? false;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: Checkbox(
                          value: isCompleted,
                          onChanged: (value) => _toggleCompletion(task, value),
                        ),
                        title: Text(
                          title,
                          style: TextStyle(
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: desc.isNotEmpty ? Text(desc) : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showTaskDialog(existingTask: task),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteTask(task),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}