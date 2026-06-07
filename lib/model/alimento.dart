class Alimento {
  final int id;
  final String nome;
  final String fotoCaminho;
  final String categoria;
  final String tipo;

  Alimento({
    required this.id,
    required this.nome,
    required this.fotoCaminho,
    required this.categoria,
    required this.tipo,
  });

  factory Alimento.fromJson(Map<String, dynamic> json) {
    return Alimento(
      id: json['id'] ?? 0,
      nome: json['nome'] ?? '',
      fotoCaminho: json['foto'] ?? '', 
      categoria: json['categoria'] ?? '', 
      tipo: json['tipo'] ?? '',
    );
  }

  String toTexto() {
    return "Alimento: $nome\nCategoria: $categoria\nTipo: $tipo";
  }
}