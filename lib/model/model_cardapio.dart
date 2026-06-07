class Cardapio {
  final String nomeCardapio;
  final String nomeUsuario;
  final String cafe;
  final String almoco;
  final String janta;

  const Cardapio({
    required this.nomeCardapio,
    required this.nomeUsuario,
    required this.cafe,
    required this.almoco,
    required this.janta,
  });

  String toTexto() => '📋 *$nomeCardapio*\n• Café: $cafe\n• Almoço: $almoco\n• Janta: $janta';

  factory Cardapio.fromJson(Map<String, dynamic> json) => Cardapio(
        nomeCardapio: json['nome_cardapio'] as String,
        nomeUsuario: json['nome_usuario'] as String? ?? '',
        cafe: json['cafe'] as String? ?? '',
        almoco: json['almoco'] as String? ?? '',
        janta: json['janta'] as String? ?? '',
      );
}