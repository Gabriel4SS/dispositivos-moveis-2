import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class Exercise3 extends StatefulWidget {
  @override
  _Exercise3State createState() => _Exercise3State();
}

class _Exercise3State extends State<Exercise3> {
  List<DiaryEntry> entries = [];
  List<DiaryEntry> filteredEntries = [];
  TextEditingController titleController = TextEditingController();
  TextEditingController contentController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadEntries();
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/diary_entries.json');
  }

  Future<void> loadEntries() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        String content = await file.readAsString();
        List<dynamic> jsonData = json.decode(content);
        setState(() {
          entries = jsonData.map((e) => DiaryEntry.fromJson(e)).toList();
          filteredEntries = List.from(entries);
        });
      }
    } catch (e) {
      print('Erro ao carregar entradas: $e');
    }
  }

  Future<void> saveEntries() async {
    final file = await _localFile;
    String jsonData = json.encode(entries.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonData);
  }

  void addEntry(String title, String content) {
    final date = DateTime.now().toString().split(' ')[0];
    final entry = DiaryEntry(title: title, content: content, date: date);
    setState(() {
      entries.add(entry);
      filteredEntries = List.from(entries);
    });
    saveEntries();
    titleController.clear();
    contentController.clear();
  }

  void searchEntries(String query) {
    setState(() {
      filteredEntries = entries
          .where((e) => e.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void deleteEntry(int index) {
    setState(() {
      entries.remove(filteredEntries[index]);
      filteredEntries = List.from(entries);
    });
    saveEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                  labelText: 'Buscar por título',
                  border: OutlineInputBorder()),
              onChanged: searchEntries,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredEntries.length,
              itemBuilder: (context, index) {
                final entry = filteredEntries[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(entry.title),
                    subtitle: Text('${entry.date}\n${entry.content}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteEntry(index),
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
                  controller: titleController,
                  decoration: InputDecoration(
                      labelText: 'Título', border: OutlineInputBorder()),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: contentController,
                  decoration: InputDecoration(
                      labelText: 'Conteúdo', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        contentController.text.isNotEmpty) {
                      addEntry(titleController.text, contentController.text);
                    }
                  },
                  child: Text('Adicionar Entrada'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class DiaryEntry {
  String title;
  String content;
  String date;

  DiaryEntry({required this.title, required this.content, required this.date});

  Map<String, dynamic> toJson() =>
      {'title': title, 'content': content, 'date': date};

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
        title: json['title'], content: json['content'], date: json['date']);
  }
}
