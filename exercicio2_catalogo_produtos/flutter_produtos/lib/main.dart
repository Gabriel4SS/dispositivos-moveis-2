import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart'; // para kIsWeb

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List produtos = [];

  late final String apiBaseUrl;

  final nomeController = TextEditingController();
  final precoController = TextEditingController();
  final descController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Detecta se é Web ou Mobile
    if (kIsWeb) {
      apiBaseUrl = 'http://localhost:3000';
    } else {
      apiBaseUrl = 'http://10.0.2.2:3000';
    }

    fetchProdutos();
  }

  // GET
  Future<void> fetchProdutos() async {
    try {
      final res = await http.get(Uri.parse('$apiBaseUrl/produtos'));
      if (res.statusCode == 200) {
        setState(() {
          produtos = json.decode(res.body);
        });
      } else {
        setState(() => produtos = []);
      }
    } catch (e) {
      print('Erro ao buscar produtos: $e');
      setState(() => produtos = []);
    }
  }

  // POST
  Future<void> addProduto() async {
    final nome = nomeController.text;
    final preco = double.tryParse(precoController.text) ?? 0.0;
    final desc = descController.text;

    try {
      final res = await http.post(
        Uri.parse('$apiBaseUrl/produtos'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'nome': nome, 'preco': preco, 'descricao': desc}),
      );
      if (res.statusCode == 200) fetchProdutos();
      nomeController.clear();
      precoController.clear();
      descController.clear();
    } catch (e) {
      print('Erro ao adicionar produto: $e');
    }
  }

  // DELETE
  Future<void> deleteProduto(int id) async {
    try {
      final res = await http.delete(Uri.parse('$apiBaseUrl/produtos/$id'));
      if (res.statusCode == 200) fetchProdutos();
    } catch (e) {
      print('Erro ao deletar produto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Catálogo de Produtos')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(controller: nomeController, decoration: InputDecoration(labelText: 'Nome')),
                  TextField(controller: precoController, decoration: InputDecoration(labelText: 'Preço')),
                  TextField(controller: descController, decoration: InputDecoration(labelText: 'Descrição')),
                  ElevatedButton(onPressed: addProduto, child: Text('Adicionar Produto')),
                ],
              ),
            ),
            Expanded(
              child: produtos.isEmpty
                  ? Center(child: Text('Nenhum produto encontrado'))
                  : ListView.builder(
                      itemCount: produtos.length,
                      itemBuilder: (ctx, i) {
                        final produto = produtos[i];
                        return ListTile(
                          title: Text('${produto['nome']} - \$${produto['preco'].toString()}'),
                          subtitle: Text(produto['descricao']),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteProduto(produto['id']),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: fetchProdutos,
          child: Icon(Icons.refresh),
        ),
      ),
    );
  }
}
