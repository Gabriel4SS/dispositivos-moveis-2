import 'package:flutter/material.dart';

void main() {
  runApp(Ex1());
}

// Widget principal do aplicativo
class Ex1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Remove a tag "DEBUG"
      title: 'calculadora de temperatura',
      theme: ThemeData(
        primaryColor: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
        textTheme: TextTheme(
          bodyMedium: TextStyle(fontSize: 18, color: Colors.black87),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(), // Borda padrão para os campos de texto
        ),
      ),
      home: TextInputPage(),
    );
  }
}

// Widget com estado para capturar e exibir o texto digitado
class TextInputPage extends StatefulWidget {
  @override
  _TextInputPageState createState() => _TextInputPageState();
}

class _TextInputPageState extends State<TextInputPage> {
  // Controlador que permite acessar o conteúdo digitado no TextField
  final TextEditingController _controller = TextEditingController();

  // Texto que será exibido na tela após digitar
  String _textoDigitado = '';

  // Função que atualiza o estado com o texto do controlador
  void _atualizarTexto() {
    setState(() {
      _textoDigitado = _controller.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar com título e cor personalizada
      appBar: AppBar(
        title: Text('Calculadora de Temperatura'),
        backgroundColor: Colors.teal,
      ),

      body: Padding(
        padding: const EdgeInsets.all(
          20.0,
        ), // Espaçamento em volta de todo o conteúdo
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch, // Ocupa a largura toda
          children: [
            Text(
              'Digite abaixo:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.teal[800],
              ),
            ),

            SizedBox(height: 12),

            // Campo de texto onde o usuário digita
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: 'insira a temperatura em °C',
              prefixIcon: Icon(Icons.numbers),
            ),
            keyboardType: TextInputType.number, // <-- abre teclado numérico
            onSubmitted: (_) => _atualizarTexto(),
          ),


            // Botão que atualiza o texto exibido
            ElevatedButton.icon(
              onPressed: _atualizarTexto,
              icon: Icon(Icons.check),
              label: Text('Mostrar Texto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            SizedBox(height: 30),

            // Exibe o texto que foi digitado
            Text('numero digitado:', style: TextStyle(fontSize: 18)),

            SizedBox(height: 10),

            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal[50],
                border: Border.all(color: Colors.teal),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _textoDigitado.isEmpty
                    ? 'Nenhuma temperatura ainda.'
                    : (double.tryParse(_textoDigitado)! * (9 / 5) + 32).toStringAsFixed(2) + ' °F',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
