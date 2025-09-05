import 'package:flutter/material.dart';

void main() {
  runApp(EX2());
}

class EX2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MediaPage(),
    );
  }
}

class MediaPage extends StatefulWidget {
  @override
  _MediaPageState createState() => _MediaPageState();
}

class _MediaPageState extends State<MediaPage> {
  final n1 = TextEditingController();
  final n2 = TextEditingController();
  final n3 = TextEditingController();
  String resultado = "";

  void calcularMedia() {
    double nota1 = double.tryParse(n1.text) ?? 0;
    double nota2 = double.tryParse(n2.text) ?? 0;
    double nota3 = double.tryParse(n3.text) ?? 0;
    double media = (nota1 + nota2 + nota3) / 3;

    setState(() {
      resultado = "Média: ${media.toStringAsFixed(2)}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Média Aritmética")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: n1, decoration: InputDecoration(labelText: "Nota 1"), keyboardType: TextInputType.number),
            TextField(controller: n2, decoration: InputDecoration(labelText: "Nota 2"), keyboardType: TextInputType.number),
            TextField(controller: n3, decoration: InputDecoration(labelText: "Nota 3"), keyboardType: TextInputType.number),
            SizedBox(height: 20),
            ElevatedButton(onPressed: calcularMedia, child: Text("Calcular")),
            SizedBox(height: 20),
            Text(resultado, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
