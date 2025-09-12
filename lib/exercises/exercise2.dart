import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class Exercise2 extends StatefulWidget {
  @override
  _Exercise2State createState() => _Exercise2State();
}

class _Exercise2State extends State<Exercise2> {
  List<ShoppingItem> items = [];
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/shopping_list.json');
  }

  Future<void> loadItems() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        String content = await file.readAsString();
        List<dynamic> jsonData = json.decode(content);
        setState(() {
          items = jsonData.map((e) => ShoppingItem.fromJson(e)).toList();
        });
      }
    } catch (e) {
      print('Erro ao carregar arquivo: $e');
    }
  }

  Future<void> saveItems() async {
    final file = await _localFile;
    String jsonData = json.encode(items.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonData);
  }

  void addItem(String name) {
    setState(() {
      items.add(ShoppingItem(name: name));
    });
    saveItems();
    controller.clear();
  }

  void toggleBought(int index) {
    setState(() {
      items[index].bought = !items[index].bought;
    });
    saveItems();
  }

  void removeItem(int index) {
    setState(() {
      items.removeAt(index);
    });
    saveItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                        labelText: 'Novo item',
                        border: OutlineInputBorder()),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                    onPressed: () {
                      if (controller.text.isNotEmpty) {
                        addItem(controller.text);
                      }
                    },
                    child: Text('Adicionar'))
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Checkbox(
                    value: items[index].bought,
                    onChanged: (value) => toggleBought(index),
                  ),
                  title: Text(items[index].name,
                      style: TextStyle(
                          decoration: items[index].bought
                              ? TextDecoration.lineThrough
                              : null)),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => removeItem(index),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

class ShoppingItem {
  String name;
  bool bought;

  ShoppingItem({required this.name, this.bought = false});

  Map<String, dynamic> toJson() => {'name': name, 'bought': bought};

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(name: json['name'], bought: json['bought']);
  }
}
