class UsuarioResumido {
  final String nome;
  final String fotoCaminho;
  final DateTime dataNascimento;
  
  UsuarioResumido({
    required this.nome,
    required this.fotoCaminho,
    required this.dataNascimento,
  });

  factory UsuarioResumido.fromJson(Map<String, dynamic> json) {
    return UsuarioResumido(
      nome: json['nome'] ?? '',
      fotoCaminho: json['foto'] ?? '',
      dataNascimento: DateTime.parse(json['data_nascimento']),
    );
  }

  int get idade {
    final hoje = DateTime.now();
    int anos = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) anos--;
    return anos;
  }
}