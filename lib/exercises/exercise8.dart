import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class Exercise8 extends StatefulWidget {
  @override
  _Exercise8State createState() => _Exercise8State();
}

class _Exercise8State extends State<Exercise8> {
  int currentPage = 1;
  final int totalPages = 100; // Exemplo de livro com 100 páginas

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/ebook_progress.json');
  }

  Future<void> loadProgress() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        String content = await file.readAsString();
        Map<String, dynamic> jsonData = json.decode(content);
        setState(() {
          currentPage = jsonData['currentPage'] ?? 1;
        });
      }
    } catch (e) {
      print('Erro ao carregar progresso: $e');
    }
  }

  Future<void> saveProgress() async {
    final file = await _localFile;
    String jsonData = json.encode({'currentPage': currentPage});
    await file.writeAsString(jsonData);
  }

  void nextPage() {
    if (currentPage < totalPages) {
      setState(() {
        currentPage++;
      });
      saveProgress();
    }
  }

  void prevPage() {
    if (currentPage > 1) {
      setState(() {
        currentPage--;
      });
      saveProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Leitor de E-books'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Página $currentPage de $totalPages',
              style: TextStyle(fontSize: 24),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 50),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: prevPage,
                    child: Text('Página Anterior'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: nextPage,
                    child: Text('Próxima Página'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
