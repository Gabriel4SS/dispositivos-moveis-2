import 'package:flutter/material.dart';

void main() {
  runApp(EX4());
}

class EX4 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: AreaPage());
  }
}

class AreaPage extends StatefulWidget {
  @override
  _AreaPageState createState() => _AreaPageState();
}

class _AreaPageState extends State<AreaPage> {
  final larguraController = TextEditingController();
  final alturaController = TextEditingController();
  String resultado = "";

  void calcularArea() {
    double largura = double.tryParse(larguraController.text) ?? 0;
    double altura = double.tryParse(alturaController.text) ?? 0;
    double area = largura * altura;

    setState(() {
      resultado = "Área: ${area.toStringAsFixed(2)} m²";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Área do Retângulo")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: larguraController, decoration: InputDecoration(labelText: "Largura"), keyboardType: TextInputType.number),
            TextField(controller: alturaController, decoration: InputDecoration(labelText: "Altura"), keyboardType: TextInputType.number),
            SizedBox(height: 20),
            ElevatedButton(onPressed: calcularArea, child: Text("Calcular Área")),
            SizedBox(height: 20),
            Text(resultado, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
