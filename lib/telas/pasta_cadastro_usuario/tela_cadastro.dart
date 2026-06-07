import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/telas/pasta_login/tela_login.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:app_nutricao/telas/pasta_cadastro_usuario/cadastro_field.dart';
import 'package:http/http.dart' as http;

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

class TelaCadastroUser extends StatefulWidget {
  const TelaCadastroUser({super.key});

  @override
  State<TelaCadastroUser> createState() => _TelaCadastroUserState();
}

class _TelaCadastroUserState extends State<TelaCadastroUser> {
  Uint8List? _imageBytes;
  String? _imageName;

  final _formKey = GlobalKey<FormState>();
  bool _carregando = false; 

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dataNascimentoController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();

  final _dateMask = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _dataNascimentoController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _imageBytes = result.files.first.bytes;
        _imageName = result.files.first.name;
      });
    }
  }

  Future<void> _enviarCadastro() async {
    final formValido = _formKey.currentState!.validate();
    
    if (!formValido) return;

    setState(() => _carregando = true);

    String dataDigitada = _dataNascimentoController.text;
    List<String> partesData = dataDigitada.split('/');
    String dataFormatadaMysql = "${partesData[2]}-${partesData[1]}-${partesData[0]}";

    var url = Uri.parse('http://localhost:3000/cadastrar-usuario'); 
    var request = http.MultipartRequest('POST', url);

    request.fields['nome'] = _nomeController.text.trim();
    request.fields['email'] = _emailController.text.trim();
    request.fields['data_nascimento'] = dataFormatadaMysql;
    request.fields['senha'] = _senhaController.text;

    if (_imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'foto', 
          _imageBytes!,
          filename: _imageName ?? 'perfil.png',
        ),
      );
    }

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cadastro realizado com sucesso!'), backgroundColor: Colors.green),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const TelaLogin()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro no cadastro: ${response.body}'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha na conexão com o servidor: $e'), backgroundColor: Colors.red),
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
      body: Form(
        key: _formKey,
        child: Column(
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
                          'Cadastro de Usuário',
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
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                      child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: IntrinsicHeight(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 300,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Nome completo'),
                              CadastroField(
                                controller: _nomeController, 
                                hintText: 'Ex: Maria Silva',
                                inputFormatters: [CapitalizeWordsFormatter()],
                                prefixIcon: Icons.person_outline,
                              ),
    
                              const SizedBox(height: 20),
    
                              _buildLabel('E-mail'),
                              CadastroField(
                                controller: _emailController, 
                                hintText: 'exemplo@email.com',
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.email_outlined,
                              ),
    
                              const SizedBox(height: 20),
    
                              _buildLabel('Data de nascimento'),
                              CadastroField(
                                controller: _dataNascimentoController, 
                                hintText: 'dd/mm/aaaa',
                                keyboardType: TextInputType.number,
                                inputFormatters: [_dateMask],
                                prefixIcon: Icons.calendar_today_outlined,
                              ),
    
                              const SizedBox(height: 20),
    
                              _buildLabel('Senha'),
                              CadastroField(
                                controller: _senhaController, 
                                hintText: 'Mínimo 6 caracteres',
                                isSenha: true,
                                prefixIcon: Icons.lock_outline,
                              ),
    
                              const SizedBox(height: 32),
    
                              Center(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Paleta.verde3,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                                  ),
                                  onPressed: _carregando ? null : _enviarCadastro, 
                                  child: _carregando 
                                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : const Text(
                                          'Cadastrar usuário',
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
    
                        const SizedBox(width: 40),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                width: 160,
                                height: 190,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  border: Border.all(color: Paleta.verde3, width: 2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: _imageBytes == null
                                    ? Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), shape: BoxShape.circle),
                                            child: const Icon(Icons.camera_alt_outlined, color: Paleta.verde3, size: 26),
                                          ),
                                          const SizedBox(height: 10),
                                          const Text(
                                            'Adicionar\nfoto de perfil',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: Paleta.verde3, fontSize: 12, fontWeight: FontWeight.w500),
                                          ),
                                          const SizedBox(height: 6),
                                          Text('PNG, JPG', style: TextStyle(color: Paleta.verde2, fontSize: 11)),
                                        ],
                                      )
                                    : Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                                          ),
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: GestureDetector(
                                              onTap: _pickImage,
                                              child: const CircleAvatar(
                                                radius: 14,
                                                backgroundColor: Paleta.verde3,
                                                child: Icon(Icons.edit, size: 14, color: Colors.white),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            ),
                            const SizedBox(height: 8),
                            Text('Foto opcional', style: TextStyle(color: Paleta.verde2, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          texto.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.verde3, letterSpacing: 0.8),
        ),
      );
}