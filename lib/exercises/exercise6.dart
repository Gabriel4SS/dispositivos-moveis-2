import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class Exercise6 extends StatefulWidget {
  @override
  _Exercise6State createState() => _Exercise6State();
}

class _Exercise6State extends State<Exercise6> {
  late Database database;
  List<Task> tasks = [];

  TextEditingController titleController = TextEditingController();
  String selectedPriority = "Média";

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'tasks.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            priority TEXT
          )
        ''');
      },
    );

    loadTasks();
  }

  Future<void> loadTasks() async {
    final List<Map<String, dynamic>> maps =
        await database.query('tasks', orderBy: '''
          CASE 
            WHEN priority = 'Alta' THEN 1
            WHEN priority = 'Média' THEN 2
            WHEN priority = 'Baixa' THEN 3
          END
        ''');

    setState(() {
      tasks = List.generate(
        maps.length,
        (i) => Task(
          id: maps[i]['id'],
          title: maps[i]['title'],
          priority: maps[i]['priority'],
        ),
      );
    });
  }

  Future<void> addTask(String title, String priority) async {
    await database.insert(
      'tasks',
      {'title': title, 'priority': priority},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    loadTasks();
    titleController.clear();
    selectedPriority = "Média";
  }

  Future<void> deleteTask(int id) async {
    await database.delete('tasks', where: 'id = ?', whereArgs: [id]);
    loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Lista de tarefas
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: Text('Prioridade: ${task.priority}'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteTask(task.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          // Formulário de nova tarefa
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Título da Tarefa',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                DropdownButton<String>(
                  value: selectedPriority,
                  items: ["Alta", "Média", "Baixa"]
                      .map((priority) => DropdownMenuItem(
                            child: Text(priority),
                            value: priority,
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPriority = value!;
                    });
                  },
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty) {
                      addTask(titleController.text, selectedPriority);
                    }
                  },
                  child: Text('Adicionar Tarefa'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Task {
  final int id;
  final String title;
  final String priority;

  Task({
    required this.id,
    required this.title,
    required this.priority,
  });
}
