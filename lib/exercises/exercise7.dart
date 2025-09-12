import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class Exercise7 extends StatefulWidget {
  @override
  _Exercise7State createState() => _Exercise7State();
}

class _Exercise7State extends State<Exercise7> {
  late Database database;
  List<Movie> movies = [];
  List<Movie> filteredMovies = [];

  TextEditingController titleController = TextEditingController();
  TextEditingController directorController = TextEditingController();
  TextEditingController yearController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'movies.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE movies(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            director TEXT,
            year INTEGER
          )
        ''');
      },
    );

    loadMovies();
  }

  Future<void> loadMovies() async {
    final List<Map<String, dynamic>> maps = await database.query('movies', orderBy: 'title');
    setState(() {
      movies = List.generate(
        maps.length,
        (i) => Movie(
          id: maps[i]['id'],
          title: maps[i]['title'],
          director: maps[i]['director'],
          year: maps[i]['year'],
        ),
      );
      filteredMovies = List.from(movies);
    });
  }

  void searchMovies(String query) {
    setState(() {
      filteredMovies = movies
          .where((movie) =>
              movie.title.toLowerCase().contains(query.toLowerCase()) ||
              movie.director.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> addMovie(String title, String director, int year) async {
    await database.insert(
      'movies',
      {'title': title, 'director': director, 'year': year},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    loadMovies();
    titleController.clear();
    directorController.clear();
    yearController.clear();
  }

  Future<void> deleteMovie(int id) async {
    await database.delete('movies', where: 'id = ?', whereArgs: [id]);
    loadMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Busca
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                  labelText: 'Buscar por título ou diretor',
                  border: OutlineInputBorder()),
              onChanged: searchMovies,
            ),
          ),
          // Lista de filmes
          Expanded(
            child: ListView.builder(
              itemCount: filteredMovies.length,
              itemBuilder: (context, index) {
                final movie = filteredMovies[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(movie.title),
                    subtitle: Text('Diretor: ${movie.director}\nAno: ${movie.year}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteMovie(movie.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          // Formulário de novo filme
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: directorController,
                  decoration: InputDecoration(
                    labelText: 'Diretor',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: yearController,
                  decoration: InputDecoration(
                    labelText: 'Ano',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        directorController.text.isNotEmpty &&
                        yearController.text.isNotEmpty) {
                      addMovie(titleController.text, directorController.text,
                          int.tryParse(yearController.text) ?? 0);
                    }
                  },
                  child: Text('Adicionar Filme'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Movie {
  final int id;
  final String title;
  final String director;
  final int year;

  Movie({
    required this.id,
    required this.title,
    required this.director,
    required this.year,
  });
}
