import 'package:app_nutricao/telas/pasta_principal/tela_consulta.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_nutricao/telas/pasta_cadastro_alimentos/tela_cadastro_alim.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/telas/pasta_principal/tela_creditos.dart';
import 'package:app_nutricao/telas/pasta_cadastro_alimentos/criar_cardapio.dart';
import 'package:app_nutricao/telas/pasta_login/tela_login.dart';

class TelaPrincipal extends StatelessWidget {
  const TelaPrincipal({super.key});

  void _confirmarLogout(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Sair', style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w700)),
      content: const Text('Deseja realmente sair do aplicativo?', style: TextStyle(color: Color(0xFF388E3C), fontSize: 14)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: TextStyle(color: Paleta.verde2)),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const TelaLogin()),
              (route) => false,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Paleta.verde3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: const Text('Sair', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 24),
            decoration: const BoxDecoration(
              color: Paleta.verde3,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    color: Paleta.verde2,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'APP NUTRIÇÃO',
                        style: TextStyle(
                          color: Paleta.verde2,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tela Principal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                  onTap: () => _confirmarLogout(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Image.asset(
                    'assets/logo_viva_leve.png',
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Bem-vindo(a)!',
                    style: TextStyle(
                      color: Paleta.verde3,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(color: Color(0xFFE8F5E9), thickness: 1),

                  const SizedBox(height: 16),

                  _BotaoMenu(
                    icon: Icons.add_circle_outline,
                    titulo: 'Cadastrar Alimento',
                    subtitulo: 'Adicionar novo item',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TelaCadastroAlim(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _BotaoMenu(
                    icon: Icons.restaurant_menu_outlined,
                    titulo: 'Novo Cardápio',
                    subtitulo: 'Criar novo cardápio',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TelaNovoCardapio(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _BotaoMenu(
                    icon: Icons.search_outlined,
                    titulo: 'Consultar Itens e Compartilhar',
                    subtitulo: 'Ver alimentos e cardápios salvos',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TelaConsulta(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _BotaoMenu(
                    icon: Icons.info_outline,
                    titulo: 'Créditos',
                    subtitulo: 'Sobre o aplicativo',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TelaCreditos(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoMenu extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  const _BotaoMenu({
    required this.icon,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Paleta.verde3, size: 20),
        ),
        title: Text(
          titulo,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1B5E20),
          ),
        ),
        subtitle: Text(
          subtitulo,
          style: TextStyle(
            fontSize: 12,
            color: Paleta.verde2,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: Paleta.verde2, size: 20),
        onTap: onTap,
      ),
    );
  }
}