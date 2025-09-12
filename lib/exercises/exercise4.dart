import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class Exercise4 extends StatefulWidget {
  @override
  _Exercise4State createState() => _Exercise4State();
}

class _Exercise4State extends State<Exercise4> {
  late Database database;
  List<PasswordEntry> entries = [];

  TextEditingController serviceController = TextEditingController();
  TextEditingController userController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'passwords.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE passwords(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            service TEXT,
            username TEXT,
            password TEXT
          )
        ''');
      },
    );

    loadEntries();
  }

  Future<void> loadEntries() async {
    final List<Map<String, dynamic>> maps =
        await database.query('passwords', orderBy: 'service');
    setState(() {
      entries = List.generate(
        maps.length,
        (i) => PasswordEntry(
          id: maps[i]['id'],
          service: maps[i]['service'],
          username: maps[i]['username'],
          password: maps[i]['password'],
        ),
      );
    });
  }

  Future<void> addEntry(String service, String username, String password) async {
    await database.insert(
      'passwords',
      {'service': service, 'username': username, 'password': password},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    loadEntries();
    serviceController.clear();
    userController.clear();
    passwordController.clear();
  }

  Future<void> deleteEntry(int id) async {
    await database.delete('passwords', where: 'id = ?', whereArgs: [id]);
    loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(entry.service),
                    subtitle: Text('Usuário: ${entry.username}\nSenha: ${entry.password}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteEntry(entry.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: serviceController,
                  decoration: InputDecoration(
                    labelText: 'Serviço',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: userController,
                  decoration: InputDecoration(
                    labelText: 'Usuário',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (serviceController.text.isNotEmpty &&
                        userController.text.isNotEmpty &&
                        passwordController.text.isNotEmpty) {
                      addEntry(serviceController.text, userController.text, passwordController.text);
                    }
                  },
                  child: Text('Adicionar Senha'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PasswordEntry {
  final int id;
  final String service;
  final String username;
  final String password;

  PasswordEntry({
    required this.id,
    required this.service,
    required this.username,
    required this.password,
  });
}
