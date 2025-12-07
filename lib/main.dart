import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

void main() {
  runApp(const HomeManagerPro());
}

class HomeManagerPro extends StatefulWidget {
  const HomeManagerPro({super.key});

  @override
  _HomeManagerProState createState() => _HomeManagerProState();
}

class _HomeManagerProState extends State<HomeManagerPro> {
  bool isDarkMode = false;
  int currentTab = 0;
  String searchQuery = "";
  String dateTimeString = "";

  List<String> categories = [
    'Groceries',
    'Chores',
    'Appointments',
    'Kitchen Notes',
  ];

  Map<String, List<Task>> tasks = {
    'Groceries': [],
    'Chores': [],
    'Appointments': [],
    'Kitchen Notes': [],
  };

  Map<String, Color> categoryColors = {
    'Groceries': Colors.green,
    'Chores': Colors.orange,
    'Appointments': Colors.blue,
    'Kitchen Notes': Colors.purple,
  };

  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();
    _initPrefs();
    _startClock();
  }

  void _startClock() {
    Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      setState(() {
        dateTimeString =
            "${_weekdayString(now.weekday)}, ${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}  "
            "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
      });
    });
  }

  String _weekdayString(int weekday) {
    switch (weekday) {
      case 1:
        return "Mon";
      case 2:
        return "Tue";
      case 3:
        return "Wed";
      case 4:
        return "Thu";
      case 5:
        return "Fri";
      case 6:
        return "Sat";
      case 7:
        return "Sun";
      default:
        return "";
    }
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();

    setState(() {
      isDarkMode = prefs.getBool('darkMode') ?? false;

      for (var cat in categories) {
        String? jsonData = prefs.getString(cat);

        if (jsonData != null) {
          tasks[cat] = (jsonDecode(jsonData) as List)
              .map((e) => Task.fromJson(e))
              .toList();
        } else {
          tasks[cat] = [];
        }
      }
    });
  }

  Future<void> _saveTasks(String category) async {
    await prefs.setString(category, jsonEncode(tasks[category]));
  }

  Future<void> _toggleTheme() async {
    setState(() => isDarkMode = !isDarkMode);
    await prefs.setBool('darkMode', isDarkMode);
  }

  void _addTask(String category, String title, String note, Priority priority) {
    setState(() {
      tasks[category]!.add(Task(title: title, note: note, priority: priority));
    });
    _saveTasks(category);
  }

  void _toggleComplete(String category, int index) {
    setState(() {
      tasks[category]![index].completed = !tasks[category]![index].completed;
      _sortTasks(category);
    });
    _saveTasks(category);
  }

  void _sortTasks(String category) {
    tasks[category]!.sort((a, b) {
      if (a.completed && !b.completed) return 1;
      if (!a.completed && b.completed) return -1;
      return 0;
    });
  }

  void _deleteTask(String category, int index) {
    setState(() {
      tasks[category]!.removeAt(index);
    });
    _saveTasks(category);
  }

  List<Task> _filteredTasks(String category) {
    final categoryTasks = tasks[category] ?? [];
    if (searchQuery.isEmpty) return categoryTasks;
    return categoryTasks
        .where(
          (t) =>
              t.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
              t.note.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        primarySwatch: Colors.deepPurple,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Home Manager Pro"),
          actions: [
            Center(
              child: Text(dateTimeString, style: const TextStyle(fontSize: 14)),
            ),
            const SizedBox(width: 16),
            IconButton(
              icon: Icon(isDarkMode ? Icons.wb_sunny : Icons.nightlight_round),
              onPressed: _toggleTheme,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search tasks...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
              ),
            ),
          ),
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentTab,
              onDestinationSelected: (index) {
                setState(() => currentTab = index);
              },
              labelType: NavigationRailLabelType.all,
              destinations: [
                NavigationRailDestination(
                  icon: Icon(
                    Icons.shopping_cart,
                    color: categoryColors['Groceries'],
                  ),
                  label: const Text("Groceries"),
                ),
                NavigationRailDestination(
                  icon: Icon(
                    Icons.cleaning_services,
                    color: categoryColors['Chores'],
                  ),
                  label: const Text("Chores"),
                ),
                NavigationRailDestination(
                  icon: Icon(
                    Icons.calendar_month,
                    color: categoryColors['Appointments'],
                  ),
                  label: const Text("Appointments"),
                ),
                NavigationRailDestination(
                  icon: Icon(
                    Icons.kitchen,
                    color: categoryColors['Kitchen Notes'],
                  ),
                  label: const Text("Kitchen Notes"),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: TaskBoard(
                category: categories[currentTab],
                tasks: _filteredTasks(categories[currentTab]),
                addTask: _addTask,
                toggleComplete: _toggleComplete,
                deleteTask: _deleteTask,
                categoryColor: categoryColors[categories[currentTab]]!,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum Priority { High, Medium, Low }

class TaskBoard extends StatefulWidget {
  final String category;
  final List<Task> tasks;
  final Function(String, String, String, Priority) addTask;
  final Function(String, int) toggleComplete;
  final Function(String, int) deleteTask;
  final Color categoryColor;

  const TaskBoard({
    super.key,
    required this.category,
    required this.tasks,
    required this.addTask,
    required this.toggleComplete,
    required this.deleteTask,
    required this.categoryColor,
  });

  @override
  _TaskBoardState createState() => _TaskBoardState();
}

class _TaskBoardState extends State<TaskBoard> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  Priority selectedPriority = Priority.Medium;

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.High:
        return Colors.red;
      case Priority.Medium:
        return Colors.orange;
      case Priority.Low:
        return Colors.green;
    }
  }

  String _truncateWords(String text, int wordLimit) {
    final words = text.split(' ');
    if (words.length <= wordLimit) return text;
    return '${words.sublist(0, wordLimit).join(' ')}...';
  }

  void _showEditDialog(Task task, int index) {
    final TextEditingController editTitle = TextEditingController(
      text: task.title,
    );
    final TextEditingController editNote = TextEditingController(
      text: task.note,
    );
    Priority editPriority = task.priority;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: editTitle,
              decoration: const InputDecoration(labelText: "Task Title"),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: editNote,
              decoration: const InputDecoration(labelText: "Optional Note"),
            ),
            const SizedBox(height: 6),
            DropdownButton<Priority>(
              value: editPriority,
              items: Priority.values
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(
                        p.toString().split(".").last,
                        style: TextStyle(color: _priorityColor(p)),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (p) {
                setState(() => editPriority = p!);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () {
              setState(() {
                task.title = editTitle.text.trim();
                task.note = editNote.text.trim();
                task.priority = editPriority;
              });
              // Save updated tasks
              SharedPreferences.getInstance().then(
                (prefs) =>
                    prefs.setString(widget.category, jsonEncode(widget.tasks)),
              );
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: "Task Title",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: "Optional Note",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<Priority>(
                value: selectedPriority,
                items: Priority.values
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(
                          p.toString().split(".").last,
                          style: TextStyle(color: _priorityColor(p)),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (p) {
                  setState(() => selectedPriority = p!);
                },
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                child: const Text("Add"),
                onPressed: () {
                  if (_titleController.text.trim().isNotEmpty) {
                    widget.addTask(
                      widget.category,
                      _titleController.text.trim(),
                      _noteController.text.trim(),
                      selectedPriority,
                    );
                    _titleController.clear();
                    _noteController.clear();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = (constraints.maxWidth ~/ 250).clamp(1, 4);
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 3 / 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: widget.tasks.length,
                  itemBuilder: (context, i) {
                    final task = widget.tasks[i];
                    return Card(
                      color: task.completed
                          ? Colors.grey[400]
                          : widget.categoryColor.withOpacity(0.3),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: task.completed,
                                  onChanged: (_) {
                                    widget.toggleComplete(widget.category, i);
                                  },
                                ),
                                Expanded(
                                  child: Text(
                                    _truncateWords(task.title, 8),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _priorityColor(task.priority),
                                      decoration: task.completed
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showEditDialog(task, i),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () =>
                                      widget.deleteTask(widget.category, i),
                                ),
                              ],
                            ),
                            if (task.note.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 8, top: 4),
                                child: Text(
                                  _truncateWords(task.note, 12),
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Task {
  String title;
  String note;
  bool completed;
  Priority priority;

  Task({
    required this.title,
    this.note = "",
    this.completed = false,
    this.priority = Priority.Medium,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'note': note,
    'completed': completed,
    'priority': priority.index,
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      title: json['title'],
      note: json['note'] ?? "",
      completed: json['completed'],
      priority: Priority.values[json['priority']],
    );
  }
}
