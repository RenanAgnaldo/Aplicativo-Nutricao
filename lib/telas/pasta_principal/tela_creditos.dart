import 'package:flutter/material.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/telas/pasta_login/tela_login.dart';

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

class TelaCreditos extends StatelessWidget {
  const TelaCreditos({super.key});

  static const List<Map<String, String>> _devs = [
    {'nome': 'Alisson',   'role': 'Desenvolvedor'},
    {'nome': 'Guilherme', 'role': 'Desenvolvedor'},
    {'nome': 'Marina',    'role': 'Desenvolvedora'},
    {'nome': 'Rafael',    'role': 'Desenvolvedor'},
    {'nome': 'Renan',     'role': 'Desenvolvedor'},
  ];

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
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back, color: Paleta.verde3, size: 20),
                  ),
                ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'APP NUTRIÇÃO',
                        style: TextStyle(color: Paleta.verde2, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Créditos',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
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
                    child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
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

                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                      border: Border.all(color: Paleta.verde2, width: 2),
                    ),
                    child: const Icon(Icons.restaurant_menu_outlined, color: Paleta.verde3, size: 36),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'App Nutrição',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Paleta.verde2),
                    ),
                    child: const Text(
                      'Versão 1.0',
                      style: TextStyle(color: Paleta.verde3, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ),

                  const SizedBox(height: 28),
                  const Divider(color: Color(0xFFE8F5E9), thickness: 1),
                  const SizedBox(height: 16),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'DESENVOLVEDORES',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.verde3, letterSpacing: 1.2),
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...(_devs.map((dev) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                          child: const Icon(Icons.person_outline, color: Paleta.verde3, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(dev['nome']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                            Text(dev['role']!, style: const TextStyle(fontSize: 12, color: Paleta.verde2)),
                          ],
                        ),
                      ],
                    ),
                  ))),

                  const SizedBox(height: 24),

                  const Text(
                    '© 2025 App Nutrição. Todos os direitos reservados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Paleta.verde2),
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