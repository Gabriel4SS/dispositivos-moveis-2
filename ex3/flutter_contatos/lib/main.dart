import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'db_helper.dart';
import 'contato_model.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final db = DBHelper.instance;
  List<Contato> contatos = [];
  bool loading = false;

  late final String apiBaseUrl;

  final nomeController = TextEditingController();
  final telefoneController = TextEditingController();
  final emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    apiBaseUrl = kIsWeb ? 'http://localhost:3001' : 'http://10.0.2.2:3001';
    syncContatos();
  }

  Future<void> syncContatos() async {
    setState(() => loading = true);
    try {
      // GET da API
      final res = await http.get(Uri.parse('$apiBaseUrl/contatos'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        // Limpar DB local e salvar da API
        final dbList = await db.getContatos();
        for (var c in dbList) await db.deleteContato(c.id!);
        for (var c in data) {
          await db.addContato(Contato(
            nome: c['nome'],
            telefone: c['telefone'],
            email: c['email'],
          ));
        }
        loadContatos();
      }
    } catch (e) {
      print('Erro ao sincronizar: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> loadContatos() async {
    final list = await db.getContatos();
    setState(() => contatos = list);
  }

  Future<void> addContato() async {
    setState(() => loading = true);
    final contato = Contato(
      nome: nomeController.text,
      telefone: telefoneController.text,
      email: emailController.text,
    );

    try {
      // Adiciona no DB local
      await db.addContato(contato);
      loadContatos();

      // POST na API
      await http.post(
        Uri.parse('$apiBaseUrl/contatos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(contato.toMap()),
      );
    } catch (e) {
      print('Erro ao adicionar contato: $e');
    } finally {
      nomeController.clear();
      telefoneController.clear();
      emailController.clear();
      setState(() => loading = false);
    }
  }

  Future<void> deleteContato(Contato contato) async {
    setState(() => loading = true);
    try {
      await db.deleteContato(contato.id!);
      await http.delete(Uri.parse('$apiBaseUrl/contatos/${contato.id}'));
      loadContatos();
    } catch (e) {
      print('Erro ao deletar contato: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> updateContato(Contato contato) async {
    setState(() => loading = true);
    final updated = Contato(
      id: contato.id,
      nome: nomeController.text.isEmpty ? contato.nome : nomeController.text,
      telefone: telefoneController.text.isEmpty ? contato.telefone : telefoneController.text,
      email: emailController.text.isEmpty ? contato.email : emailController.text,
    );

    try {
      await db.updateContato(updated);
      await http.put(
        Uri.parse('$apiBaseUrl/contatos/${contato.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updated.toMap()),
      );
      loadContatos();
    } catch (e) {
      print('Erro ao atualizar contato: $e');
    } finally {
      nomeController.clear();
      telefoneController.clear();
      emailController.clear();
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Gerenciador de Contatos')),
        body: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      TextField(controller: nomeController, decoration: InputDecoration(labelText: 'Nome')),
                      TextField(controller: telefoneController, decoration: InputDecoration(labelText: 'Telefone')),
                      TextField(controller: emailController, decoration: InputDecoration(labelText: 'Email')),
                      ElevatedButton(onPressed: addContato, child: Text('Adicionar Contato')),
                      ElevatedButton(onPressed: syncContatos, child: Text('Sincronizar')),
                    ],
                  ),
                ),
                Expanded(
                  child: contatos.isEmpty
                      ? Center(child: Text('Nenhum contato'))
                      : ListView.builder(
                          itemCount: contatos.length,
                          itemBuilder: (ctx, i) {
                            final c = contatos[i];
                            return ListTile(
                              title: Text(c.nome),
                              subtitle: Text('${c.telefone}\n${c.email}'),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => updateContato(c)),
                                  IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => deleteContato(c)),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
            if (loading)
              Container(
                color: Colors.black54,
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
