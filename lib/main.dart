import 'package:flutter/material.dart';
import 'package:teste/ex1.dart';
import 'package:teste/ex2.dart';
import 'package:teste/ex3.dart';
import 'package:teste/ex4.dart';
import 'package:teste/ex5.dart';
import 'package:teste/ex5_2.dart';

void main() {
  runApp(MyApp());
}

/// APP PRINCIPAL
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/", // rota inicial
      routes: {
        "/": (context) => MenuPage(),
        "/ex1": (context) => Ex1(),
        "/ex2": (context) => EX2(),
        "/ex3": (context) => EX3(),
        "/ex4": (context) => EX4(),
        "/ex5": (context) => EX5(),
        "/ex5_2": (context) => EX5_2(),

      },
    );
  }
}

/// MENU INICIAL
class MenuPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Escolha o Exercício")),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex1"),
            child: Text("Exercício 1 - Conversão de temperatura"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex2"),
            child: Text("Exercício 2 - Média Aritmética"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex3"),
            child: Text("Exercício 3 - Desconto"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex4"),
            child: Text("Exercício 4 - Área do Retângulo"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex5"),
            child: Text("Exercício 5.1 - Lista de Compras"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, "/ex5_2"),
            child: Text("Exercício 5.2 - Cadastro de Tarefas"),
          ),
        ],
      ),
    );
  }
}
