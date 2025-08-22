import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List tarefas = [];
  final String apiBaseUrl = 'http://localhost:3000';

  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTarefas();
  }

  // GET
  Future<void> fetchTarefas() async {
    try {
      final res = await http.get(Uri.parse('$apiBaseUrl/tarefas'));
      if (res.statusCode == 200) {
        setState(() {
          tarefas = json.decode(res.body);
        });
      } else {
        setState(() => tarefas = []);
      }
    } catch (e) {
      print('Erro ao buscar tarefas: $e');
      setState(() => tarefas = []);
    }
  }

  // POST
  Future<void> addTarefa(String titulo, String descricao) async {
    try {
      final res = await http.post(
        Uri.parse('$apiBaseUrl/tarefas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'titulo': titulo, 'descricao': descricao}),
      );
      if (res.statusCode == 200) {
        fetchTarefas();
        tituloController.clear();
        descricaoController.clear();
      }
    } catch (e) {
      print('Erro ao adicionar tarefa: $e');
    }
  }

  // DELETE
  Future<void> deleteTarefa(int id) async {
    try {
      final res = await http.delete(Uri.parse('$apiBaseUrl/tarefas/$id'));
      if (res.statusCode == 200) {
        fetchTarefas();
      }
    } catch (e) {
      print('Erro ao deletar tarefa: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Tarefas')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: tituloController,
                    decoration: InputDecoration(labelText: 'Título'),
                  ),
                  TextField(
                    controller: descricaoController,
                    decoration: InputDecoration(labelText: 'Descrição'),
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      addTarefa(tituloController.text, descricaoController.text);
                    },
                    child: const Text('Adicionar Tarefa'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tarefas.isEmpty
                  ? const Center(child: Text('Nenhuma tarefa encontrada'))
                  : ListView.builder(
                      itemCount: tarefas.length,
                      itemBuilder: (ctx, i) {
                        final tarefa = tarefas[i];
                        return ListTile(
                          title: Text(tarefa['titulo'] ?? 'Sem título'),
                          subtitle: Text(tarefa['descricao'] ?? ''),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteTarefa(i),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: fetchTarefas,
          child: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}
