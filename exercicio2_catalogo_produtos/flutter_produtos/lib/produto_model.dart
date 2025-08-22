class Produto {
  int? id;
  String nome;
  double preco;
  String descricao;

  Produto({this.id, required this.nome, required this.preco, required this.descricao});

  factory Produto.fromMap(Map<String, dynamic> json) => Produto(
        id: json['id'],
        nome: json['nome'],
        preco: json['preco'],
        descricao: json['descricao'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'preco': preco,
        'descricao': descricao,
      };
}