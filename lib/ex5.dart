import 'package:flutter/material.dart';

void main() {
  runApp(EX5());
}

class EX5 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: ListaComprasPage());
  }
}

class ListaComprasPage extends StatefulWidget {
  @override
  _ListaComprasPageState createState() => _ListaComprasPageState();
}

class _ListaComprasPageState extends State<ListaComprasPage> {
  final itemController = TextEditingController();
  List<Map<String, dynamic>> itens = [];

  void adicionarItem() {
    if (itemController.text.isNotEmpty) {
      setState(() {
        itens.add({"nome": itemController.text, "comprado": false});
        itemController.clear();
      });
    }
  }

  void removerItem(int index) {
    setState(() {
      itens.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Lista de Compras")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: itemController, decoration: InputDecoration(labelText: "Novo Item")),
            SizedBox(height: 10),
            ElevatedButton(onPressed: adicionarItem, child: Text("Adicionar")),
            Expanded(
              child: ListView.builder(
                itemCount: itens.length,
                itemBuilder: (_, index) {
                  return ListTile(
                    leading: Checkbox(
                      value: itens[index]["comprado"],
                      onChanged: (valor) {
                        setState(() {
                          itens[index]["comprado"] = valor!;
                        });
                      },
                    ),
                    title: Text(itens[index]["nome"]),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removerItem(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
