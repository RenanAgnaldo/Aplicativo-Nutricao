import 'package:app_nutricao/telas/pasta_cadastro_alimentos/criar_cardapio.dart';
import 'package:flutter/material.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/model/model_cardapio.dart'; 

class CardAlimento extends StatelessWidget {
  final AlimentoOpcao alimento;
  final VoidCallback onCompartilhar;

  const CardAlimento({
    super.key,
    required this.alimento,
    required this.onCompartilhar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child:
            Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.lunch_dining_outlined, color: Paleta.verde3, size: 28),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alimento.nome,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _Chip(
                      label: alimento.tipo,
                      icon: Icons.category_outlined,
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: alimento.tipo,
                      icon: Icons.label_outline,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Paleta.verde3),
            onPressed: onCompartilhar,
          ),
        ],
      ),
    );
  }
}

class CardCardapio extends StatelessWidget {
  final Cardapio cardapio;
  final VoidCallback onCompartilhar;

  const CardCardapio({
    super.key,
    required this.cardapio,
    required this.onCompartilhar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cardapio.nomeCardapio,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Paleta.verde3,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share, color: Paleta.verde3),
                onPressed: onCompartilhar,
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              const Icon(Icons.person_outline, color: Paleta.verde2, size: 16),
              const SizedBox(width: 8),
              Text(
                'Criado por: ${cardapio.nomeUsuario}',
                style: TextStyle(fontSize: 12, color: Paleta.verde2),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _RefeicaoItem(icon: Icons.wb_sunny_outlined,    label: 'Café',   descricao: cardapio.cafe),
          const SizedBox(height: 8),
          _RefeicaoItem(icon: Icons.restaurant_outlined,  label: 'Almoço', descricao: cardapio.almoco),
          const SizedBox(height: 8),
          _RefeicaoItem(icon: Icons.nightlight_outlined,  label: 'Janta',  descricao: cardapio.janta),
        ],
      ),
    );
  }
}

class _RefeicaoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String descricao;

  const _RefeicaoItem({
    required this.icon,
    required this.label,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Paleta.verde2, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Paleta.verde3,
                ),
              ),
              Text(
                descricao,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _Chip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 14, color: Paleta.verde3),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}