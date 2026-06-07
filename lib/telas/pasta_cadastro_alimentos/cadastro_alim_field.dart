import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_nutricao/paleta.dart';
import 'dart:typed_data';

class CapitalizeWordsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text
        .split(' ')
        .map((word) =>
            word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
        .join(' ');
    return newValue.copyWith(text: text, selection: newValue.selection);
  }
}

class CadastroAlimentoForm extends StatefulWidget {
  const CadastroAlimentoForm({super.key});

  @override
  State<CadastroAlimentoForm> createState() => _CadastroAlimentoFormState();
}

class _CadastroAlimentoFormState extends State<CadastroAlimentoForm> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();

  String? _refeicaoSelecionada;
  final List<Map<String, String>> _refeicoes = [
    {'label': 'Café', 'emoji': '☕'},
    {'label': 'Almoço', 'emoji': '🍽️'},
    {'label': 'Janta', 'emoji': '🌙'},
  ];

  String? _tipoSelecionado;
  final List<Map<String, String>> _tipos = [
    {'label': 'Bebida', 'emoji': '🥤'},
    {'label': 'Proteína', 'emoji': '🥩'},
    {'label': 'Carboidrato', 'emoji': '🍞'},
    {'label': 'Fruta', 'emoji': '🍎'},
    {'label': 'Grão', 'emoji': '🌾'},
  ];

  Uint8List? _imagemBytes;
  final ImagePicker _picker = ImagePicker();

  Future<void> _selecionarImagem() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (foto != null) {
      final bytes = await foto.readAsBytes();
      setState(() => _imagemBytes = bytes);
    }
  }

  void _salvar() {
    final formValido = _formKey.currentState!.validate();
    final refeicaoValida = _refeicaoSelecionada != null;
    final tipoValido = _tipoSelecionado != null;

    if (!refeicaoValida || !tipoValido) {
      setState(() {});
    }

    if (formValido && refeicaoValida && tipoValido) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alimento cadastrado com sucesso!'),
          backgroundColor: Paleta.verde,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Widget _sectionLabel(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          texto,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Paleta.verde,
          ),
        ),
      );

  Widget _erroChip(String msg) => Padding(
        padding: const EdgeInsets.only(top: 6, left: 4),
        child: Text(
          msg,
          style: const TextStyle(color: Colors.red, fontSize: 12),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Cadastrar Alimento'),
        backgroundColor: Paleta.verde,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _selecionarImagem,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Paleta.verde3.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Paleta.verde3, width: 2.5),
                      image: _imagemBytes != null
                          ? DecorationImage(
                              image: MemoryImage(_imagemBytes!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _imagemBytes == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add_a_photo_outlined, size: 40, color: Paleta.verde),
                              SizedBox(height: 8),
                              Text('Adicionar foto', style: TextStyle(fontSize: 12, color: Paleta.verde)),
                            ],
                          )
                        : Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _imagemBytes = null),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _sectionLabel('Nome do alimento'),
              TextFormField(
                controller: _nomeController,
                inputFormatters: [CapitalizeWordsFormatter()],
                decoration: const InputDecoration(border: OutlineInputBorder()),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 28),
              _sectionLabel('Refeição'),
              Wrap(
                spacing: 8,
                children: _refeicoes.map((r) {
                  final selecionado = _refeicaoSelecionada == r['label'];
                  return ChoiceChip(
                    label: Text('${r['emoji']} ${r['label']}'),
                    selected: selecionado,
                    onSelected: (_) => setState(() => _refeicaoSelecionada = r['label']),
                  );
                }).toList(),
              ),
              if (_refeicaoSelecionada == null) _erroChip('Selecione uma refeição'),
              const SizedBox(height: 28),
              _sectionLabel('Tipo'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tipos.map((t) {
                  final selecionado = _tipoSelecionado == t['label'];
                  return ChoiceChip(
                    label: Text('${t['emoji']} ${t['label']}'),
                    selected: selecionado,
                    onSelected: (_) => setState(() => _tipoSelecionado = t['label']),
                  );
                }).toList(),
              ),
              if (_tipoSelecionado == null) _erroChip('Selecione um tipo'),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _salvar,
                  child: const Text('Salvar alimento'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}