import 'package:flutter/material.dart';

void main() {
  runApp(EX3());
}

class EX3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: DescontoPage());
  }
}

class DescontoPage extends StatefulWidget {
  @override
  _DescontoPageState createState() => _DescontoPageState();
}

class _DescontoPageState extends State<DescontoPage> {
  final precoController = TextEditingController();
  final descontoController = TextEditingController();
  List<String> produtos = [];

  void calcularDesconto() {
    double preco = double.tryParse(precoController.text) ?? 0;
    double desconto = double.tryParse(descontoController.text) ?? 0;

    double precoFinal = preco - (preco * desconto / 100);

    setState(() {
      produtos.add("Preço: R\$${preco.toStringAsFixed(2)} → Final: R\$${precoFinal.toStringAsFixed(2)}");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Calculadora de Desconto")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: precoController, decoration: InputDecoration(labelText: "Preço do produto"), keyboardType: TextInputType.number),
            TextField(controller: descontoController, decoration: InputDecoration(labelText: "Desconto %"), keyboardType: TextInputType.number),
            SizedBox(height: 20),
            ElevatedButton(onPressed: calcularDesconto, child: Text("Aplicar Desconto")),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: produtos.length,
                itemBuilder: (_, index) => ListTile(title: Text(produtos[index])),
              ),
            )
          ],
        ),
      ),
    );
  }
}
