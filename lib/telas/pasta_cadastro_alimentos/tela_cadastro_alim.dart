import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:http/http.dart' as http;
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

class TelaCadastroAlim extends StatefulWidget {
  const TelaCadastroAlim({super.key});
  @override
  State<TelaCadastroAlim> createState() => _TelaCadastroAlimState();
}

class _TelaCadastroAlimState extends State<TelaCadastroAlim> {
  final _formKey = GlobalKey<FormState>();
  final _nomeAlimentoController = TextEditingController(); 
  
  Uint8List? _imageBytes;
  String? _imageName; 
  String? _refeicaoSelecionada;
  String? _tipoSelecionado;
  bool _tentouSalvar = false;
  bool _carregando = false; 

  final List<Map<String, String>> _refeicoes = [
    {'label': 'Café',   'emoji': '☕'},
    {'label': 'Almoço', 'emoji': '🍽️'},
    {'label': 'Janta',  'emoji': '🌙'},
  ];

  final List<Map<String, String>> _tipos = [
    {'label': 'Bebida',      'emoji': '🥤'},
    {'label': 'Proteína',    'emoji': '🥩'},
    {'label': 'Carboidrato', 'emoji': '🍞'},
    {'label': 'Fruta',       'emoji': '🍎'},
    {'label': 'Grão',        'emoji': '🌾'},
  ];

  @override
  void dispose() {
    _nomeAlimentoController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false);
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _imageBytes = result.files.first.bytes;
        _imageName = result.files.first.name; 
      });
    }
  }

  Future<void> _salvar() async {
    setState(() => _tentouSalvar = true);
    
    final formValido = _formKey.currentState!.validate();
    
    if (formValido && _refeicaoSelecionada != null && _tipoSelecionado != null && _imageBytes != null) {
      setState(() => _carregando = true);

      try {
        var url = Uri.parse('http://localhost:3000/cadastrar-alimento');
        var request = http.MultipartRequest('POST', url);

        request.fields['nome_alimento'] = _nomeAlimentoController.text.trim();
        request.fields['refeicao'] = _refeicaoSelecionada!;
        request.fields['tipo'] = _tipoSelecionado!;

        request.files.add(
          http.MultipartFile.fromBytes(
            'foto', 
            _imageBytes!,
            filename: _imageName ?? 'alimento.jpg',
          ),
        );

        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 201) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Alimento cadastrado com sucesso!'), backgroundColor: Colors.green),
            );
            Navigator.pop(context); 
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erro ao cadastrar: Código ${response.statusCode}'), backgroundColor: Colors.red),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro de conexão com o servidor: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _carregando = false);
      }
    }
  }

  Widget _label(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(texto.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Paleta.verde3, letterSpacing: 0.8)),
  );

  Widget _erroCampo(String msg) => Padding(
    padding: const EdgeInsets.only(top: 4, left: 2),
    child: Text(msg, style: const TextStyle(color: Colors.red, fontSize: 12)),
  );

  ChoiceChip _buildChip(Map<String, String> o, String? selecionado, void Function(String) onSelecionado) {
    final ativo = selecionado == o['label'];
    return ChoiceChip(
      label: Text('${o['emoji']} ${o['label']}', overflow: TextOverflow.visible, softWrap: false),
      selected: ativo,
      onSelected: (_) => onSelecionado(o['label']!),
      selectedColor: Paleta.verde3,
      backgroundColor: const Color(0xFFE8F5E9),
      labelStyle: TextStyle(color: ativo ? Colors.white : Paleta.verde3, fontWeight: FontWeight.w500, fontSize: 13),
      side: BorderSide(color: ativo ? Paleta.verde3 : Paleta.verde2, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                  decoration: const BoxDecoration(color: Paleta.verde3, borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
                  child: Row(
                    children: [
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back, color: Paleta.verde3, size: 20)),
                      ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('APP NUTRIÇÃO', style: TextStyle(color: Paleta.verde2, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                            SizedBox(height: 2),
                            Text('Novo Alimento', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                        onTap: () => _confirmarLogout(context),
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                          child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 300,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Nome do alimento'),
                            CadastroAlimField(
                              controller: _nomeAlimentoController, 
                              hintText: 'Ex: Arroz integral', 
                              inputFormatters: [CapitalizeWordsFormatter()]
                            ),
                            const SizedBox(height: 20),
                            _label('Refeição'),
                            Wrap(
                              spacing: 6, runSpacing: 6,
                              children: _refeicoes.map((o) => _buildChip(o, _refeicaoSelecionada, (v) => setState(() => _refeicaoSelecionada = v))).toList(),
                            ),
                            if (_tentouSalvar && _refeicaoSelecionada == null) _erroCampo('Campo obrigatório'),
                            const SizedBox(height: 20),
                            _label('Tipo'),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _tipos.map((o) => _buildChip(
                                o, 
                                _tipoSelecionado, 
                                (v) => setState(() => _tipoSelecionado = v)
                              )).toList(),
                            ),
                            if (_tentouSalvar && _tipoSelecionado == null) 
                              _erroCampo('Campo obrigatório'),
                            const SizedBox(height: 36),
                            Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Paleta.verde3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 14)),
                                onPressed: _carregando ? null : _salvar, 
                                child: _carregando 
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : const Text('Cadastrar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                              ),
                            ),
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
                              width: 130, height: 160,
                              decoration: BoxDecoration(
                                color: _tentouSalvar && _imageBytes == null ? Colors.red.withOpacity(0.05) : const Color(0xFFE8F5E9),
                                border: Border.all(color: _tentouSalvar && _imageBytes == null ? Colors.red : Paleta.verde3, width: 2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _imageBytes == null
                                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: const [Icon(Icons.add_a_photo_outlined, size: 36, color: Paleta.verde3), SizedBox(height: 10), Text('Clique para\ninserir foto', textAlign: TextAlign.center, style: TextStyle(color: Paleta.verde3, fontSize: 12))])
                                  : Stack(fit: StackFit.expand, children: [
                                      ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(_imageBytes!, fit: BoxFit.cover)),
                                      Positioned(top: 6, right: 6, child: GestureDetector(onTap: _pickImage, child: CircleAvatar(radius: 14, backgroundColor: Paleta.verde3, child: const Icon(Icons.edit, size: 14, color: Colors.white)))),
                                    ]),
                            ),
                          ),
                          ),
                          if (_tentouSalvar && _imageBytes == null) ...[
                            const SizedBox(height: 4),
                            _erroCampo('Insira uma foto')
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
    return newValue.copyWith(text: text, selection: newValue.selection);
  }
}

class CadastroAlimField extends StatelessWidget {
  final TextEditingController? controller; 
  final String hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const CadastroAlimField({
    super.key, 
    this.controller, 
    required this.hintText, 
    this.keyboardType, 
    this.inputFormatters
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 350),
      child: TextFormField(
        controller: controller, 
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(16),
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.black45),
          enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Paleta.verde3, width: 2.5), borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Paleta.verde, width: 2.5), borderRadius: BorderRadius.circular(10)),
          errorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.red, width: 2), borderRadius: BorderRadius.circular(10)),
          focusedErrorBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.red, width: 2), borderRadius: BorderRadius.circular(10)),
        ),
        style: const TextStyle(color: Colors.black),
        validator: (value) { if (value == null || value.trim().isEmpty) return 'Campo obrigatório'; return null; },
      ),
    );
  }
}