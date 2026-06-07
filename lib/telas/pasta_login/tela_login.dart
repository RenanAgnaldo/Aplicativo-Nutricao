import 'package:flutter/material.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/telas/pasta_principal/tela_principal.dart';
import 'package:app_nutricao/telas/pasta_cadastro_usuario/tela_cadastro.dart';
import 'package:app_nutricao/telas/pasta_cadastro_usuario/cadastro_field.dart';
import 'package:app_nutricao/services/api_service.dart'; 

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _carregando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _tentarLogin() async {
    setState(() => _carregando = true);

    try {
      bool sucesso = await ApiService.validarLogin(
        _emailController.text.trim(),
        _senhaController.text.trim(),
      );

      if (sucesso && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => TelaPrincipal()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('E-mail ou senha incorretos!'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro de conexão: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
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
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), shape: BoxShape.circle),
                  child: const Icon(Icons.eco_outlined, color: Paleta.verde2, size: 22),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('APP NUTRIÇÃO', style: TextStyle(color: Paleta.verde2, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                    SizedBox(height: 2),
                    Text('Entrar', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLabel('Email'),
                  CadastroField(
                    controller: _emailController,
                    hintText: 'exemplo@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),
                  _buildLabel('Senha'),
                  CadastroField(
                    controller: _senhaController,
                    hintText: 'Digite sua senha',
                    isSenha: true,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _carregando ? null : _tentarLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Paleta.verde3,
                      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                    ),
                    child: _carregando 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Entrar', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                  
                  const SizedBox(height: 16),
                  Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      const Text(
                      'Não tem uma conta? ',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TelaCadastroUser())),
                        child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: const Text(
                        'Criar conta',
                        style: TextStyle(color: Paleta.verde, fontWeight: FontWeight.w600),
                        ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(texto.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.verde3)),
      );
}