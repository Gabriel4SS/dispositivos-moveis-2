import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class Exercise5 extends StatefulWidget {
  @override
  _Exercise5State createState() => _Exercise5State();
}

class _Exercise5State extends State<Exercise5> {
  late Database database;
  List<Project> projects = [];
  String filterStatus = "Todos";

  TextEditingController nameController = TextEditingController();
  TextEditingController descController = TextEditingController();
  String selectedStatus = "Em andamento";

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'projects.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            description TEXT,
            status TEXT
          )
        ''');
      },
    );

    loadProjects();
  }

  Future<void> loadProjects() async {
    List<Map<String, dynamic>> maps;
    if (filterStatus == "Todos") {
      maps = await database.query('projects', orderBy: 'name');
    } else {
      maps = await database.query('projects',
          where: 'status = ?', whereArgs: [filterStatus], orderBy: 'name');
    }

    setState(() {
      projects = List.generate(
        maps.length,
        (i) => Project(
          id: maps[i]['id'],
          name: maps[i]['name'],
          description: maps[i]['description'],
          status: maps[i]['status'],
        ),
      );
    });
  }

  Future<void> addProject(String name, String description, String status) async {
    await database.insert(
      'projects',
      {'name': name, 'description': description, 'status': status},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    loadProjects();
    nameController.clear();
    descController.clear();
    selectedStatus = "Em andamento";
  }

  Future<void> deleteProject(int id) async {
    await database.delete('projects', where: 'id = ?', whereArgs: [id]);
    loadProjects();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Filtro por status
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: filterStatus,
              items: ["Todos", "Em andamento", "Concluído"]
                  .map((status) => DropdownMenuItem(
                        child: Text(status),
                        value: status,
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  filterStatus = value!;
                });
                loadProjects();
              },
            ),
          ),
          // Lista de projetos
          Expanded(
            child: ListView.builder(
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(project.name),
                    subtitle: Text('${project.description}\nStatus: ${project.status}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteProject(project.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          // Formulário de novo projeto
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nome do Projeto',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Descrição',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                DropdownButton<String>(
                  value: selectedStatus,
                  items: ["Em andamento", "Concluído"]
                      .map((status) => DropdownMenuItem(
                            child: Text(status),
                            value: status,
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty &&
                        descController.text.isNotEmpty) {
                      addProject(nameController.text, descController.text, selectedStatus);
                    }
                  },
                  child: Text('Adicionar Projeto'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Project {
  final int id;
  final String name;
  final String description;
  final String status;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
  });
}
