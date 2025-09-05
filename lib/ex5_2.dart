import 'package:flutter/material.dart';

void main() {
  runApp(EX5_2());
}

class EX5_2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: TarefasPage());
  }
}

class Tarefa {
  String nome;
  String descricao;
  String prioridade;
  bool concluida;

  Tarefa({required this.nome, required this.descricao, required this.prioridade, this.concluida = false});
}

class TarefasPage extends StatefulWidget {
  @override
  _TarefasPageState createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  final nomeController = TextEditingController();
  final descricaoController = TextEditingController();
  String prioridadeSelecionada = "Baixa";
  List<Tarefa> tarefas = [];

  void adicionarTarefa() {
    if (nomeController.text.isNotEmpty && descricaoController.text.isNotEmpty) {
      setState(() {
        tarefas.add(Tarefa(
          nome: nomeController.text,
          descricao: descricaoController.text,
          prioridade: prioridadeSelecionada,
        ));
        nomeController.clear();
        descricaoController.clear();
        prioridadeSelecionada = "Baixa";
      });
    }
  }

  void removerTarefa(int index) {
    setState(() {
      tarefas.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Cadastro de Tarefas Diárias")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nomeController, decoration: InputDecoration(labelText: "Nome da Tarefa")),
            TextField(controller: descricaoController, decoration: InputDecoration(labelText: "Descrição")),
            SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Prioridade:"),
                RadioListTile(
                  title: Text("Baixa"),
                  value: "Baixa",
                  groupValue: prioridadeSelecionada,
                  onChanged: (valor) => setState(() => prioridadeSelecionada = valor.toString()),
                ),
                RadioListTile(
                  title: Text("Média"),
                  value: "Média",
                  groupValue: prioridadeSelecionada,
                  onChanged: (valor) => setState(() => prioridadeSelecionada = valor.toString()),
                ),
                RadioListTile(
                  title: Text("Alta"),
                  value: "Alta",
                  groupValue: prioridadeSelecionada,
                  onChanged: (valor) => setState(() => prioridadeSelecionada = valor.toString()),
                ),
              ],
            ),
            ElevatedButton(onPressed: adicionarTarefa, child: Text("Adicionar Tarefa")),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: tarefas.length,
                itemBuilder: (_, index) {
                  final tarefa = tarefas[index];
                  return Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: tarefa.concluida,
                        onChanged: (valor) {
                          setState(() {
                            tarefa.concluida = valor!;
                          });
                        },
                      ),
                      title: Text(
                        tarefa.nome,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: tarefa.concluida ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text("${tarefa.descricao}\nPrioridade: ${tarefa.prioridade}"),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => removerTarefa(index),
                      ),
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
