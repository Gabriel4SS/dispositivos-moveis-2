class Contato {
  int? id;
  String nome;
  String telefone;
  String email;

  Contato({this.id, required this.nome, required this.telefone, required this.email});

  factory Contato.fromMap(Map<String, dynamic> json) => Contato(
        id: json['id'],
        nome: json['nome'],
        telefone: json['telefone'],
        email: json['email'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'telefone': telefone,
        'email': email,
      };
}
