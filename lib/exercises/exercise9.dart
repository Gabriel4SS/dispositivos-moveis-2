import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class Exercise9 extends StatefulWidget {
  @override
  _Exercise9State createState() => _Exercise9State();
}

class _Exercise9State extends State<Exercise9> {
  late Database database;
  List<Item> items = [];

  TextEditingController nameController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  Future<void> initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'inventory.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE items(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            quantity INTEGER,
            price REAL
          )
        ''');
      },
    );

    loadItems();
  }

  Future<void> loadItems() async {
    final List<Map<String, dynamic>> maps =
        await database.query('items', orderBy: 'name');

    setState(() {
      items = List.generate(
        maps.length,
        (i) => Item(
          id: maps[i]['id'],
          name: maps[i]['name'],
          quantity: maps[i]['quantity'],
          price: maps[i]['price'],
        ),
      );
    });
  }

  Future<void> addItem(String name, int quantity, double price) async {
    await database.insert(
      'items',
      {'name': name, 'quantity': quantity, 'price': price},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    loadItems();
    nameController.clear();
    quantityController.clear();
    priceController.clear();
  }

  Future<void> updateQuantity(int id, int newQuantity) async {
    await database.update(
      'items',
      {'quantity': newQuantity},
      where: 'id = ?',
      whereArgs: [id],
    );
    loadItems();
  }

  Future<void> deleteItem(int id) async {
    await database.delete('items', where: 'id = ?', whereArgs: [id]);
    loadItems();
  }

  void incrementQuantity(Item item) {
    updateQuantity(item.id, item.quantity + 1);
  }

  void decrementQuantity(Item item) {
    if (item.quantity > 0) {
      updateQuantity(item.id, item.quantity - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Lista de itens
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(item.name),
                    subtitle:
                        Text('Quantidade: ${item.quantity}\nPreço: \$${item.price.toStringAsFixed(2)}'),
                    isThreeLine: true,
                    leading: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () => incrementQuantity(item),
                        ),
                        IconButton(
                          icon: Icon(Icons.remove),
                          onPressed: () => decrementQuantity(item),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => deleteItem(item.id),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          // Formulário de novo item
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nome do Item',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: quantityController,
                  decoration: InputDecoration(
                    labelText: 'Quantidade',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 8),
                TextField(
                  controller: priceController,
                  decoration: InputDecoration(
                    labelText: 'Preço',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty &&
                        quantityController.text.isNotEmpty &&
                        priceController.text.isNotEmpty) {
                      addItem(
                        nameController.text,
                        int.tryParse(quantityController.text) ?? 0,
                        double.tryParse(priceController.text) ?? 0.0,
                      );
                    }
                  },
                  child: Text('Adicionar Item'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Item {
  final int id;
  final String name;
  final int quantity;
  final double price;

  Item({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });
}
