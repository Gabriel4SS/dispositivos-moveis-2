// lib/exercise1.dart
import 'package:flutter/material.dart';

class Exercise1 extends StatefulWidget {
  @override
  _Exercise1State createState() => _Exercise1State();
}

class _Exercise1State extends State<Exercise1> {
  final _nomeController = TextEditingController();
  final _localController = TextEditingController();
  final _descricaoController = TextEditingController();
  DateTime? _dataSelecionada;

  final List<Map<String, dynamic>> _eventos = [];

  void _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dataSelecionada = picked;
      });
    }
  }

  void _adicionarEvento() {
    if (_nomeController.text.isNotEmpty &&
        _localController.text.isNotEmpty &&
        _dataSelecionada != null) {
      setState(() {
        _eventos.add({
          'nome': _nomeController.text,
          'data': _dataSelecionada,
          'local': _localController.text,
          'descricao': _descricaoController.text,
        });
        _nomeController.clear();
        _localController.clear();
        _descricaoController.clear();
        _dataSelecionada = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registro de Eventos')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nomeController,
              decoration: InputDecoration(labelText: 'Nome do evento'),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _dataSelecionada == null
                        ? 'Selecione a data'
                        : 'Data: ${_dataSelecionada!.day}/${_dataSelecionada!.month}/${_dataSelecionada!.year}',
                  ),
                ),
                TextButton(
                  onPressed: _selecionarData,
                  child: Text('Escolher Data'),
                )
              ],
            ),
            TextField(
              controller: _localController,
              decoration: InputDecoration(labelText: 'Local do evento'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _descricaoController,
              decoration: InputDecoration(labelText: 'Descrição'),
              maxLines: 2,
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: _adicionarEvento,
              child: Text('Adicionar Evento'),
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _eventos.length,
                itemBuilder: (context, index) {
                  final e = _eventos[index];
                  return Card(
                    child: ListTile(
                      title: Text(e['nome']),
                      subtitle: Text(
                          'Data: ${e['data'].day}/${e['data'].month}/${e['data'].year}\nLocal: ${e['local']}\nDescrição: ${e['descricao']}'),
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
