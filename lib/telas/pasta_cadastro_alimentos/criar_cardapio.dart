import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/telas/pasta_login/tela_login.dart';

const String _baseUrl = 'http://localhost:3000';

class UsuarioResumido {
  final String id;
  final String nome;
  const UsuarioResumido({required this.id, required this.nome});
  factory UsuarioResumido.fromJson(Map<String, dynamic> json) =>
      UsuarioResumido(id: json['id'].toString(), nome: json['nome'] as String);
}

class AlimentoOpcao {
  final String id;
  final String nome;
  final String tipo;
  const AlimentoOpcao({required this.id, required this.nome, required this.tipo});
  factory AlimentoOpcao.fromJson(Map<String, dynamic> json) => AlimentoOpcao(
        id: json['id'].toString(),
        nome: json['nome'] as String,
        tipo: (json['tipo'] as String).toLowerCase(),
      );
}

class _ConfigRefeicao {
  final String label;
  final String emoji;
  final IconData icon;
  final List<String> tipos;
  const _ConfigRefeicao({required this.label, required this.emoji, required this.icon, required this.tipos});
}

const _refeicoes = [
  _ConfigRefeicao(label: 'Café da Manhã', emoji: '☀️', icon: Icons.wb_sunny_outlined,   tipos: ['bebida', 'proteina', 'carboidrato']),
  _ConfigRefeicao(label: 'Almoço',        emoji: '🍽️', icon: Icons.restaurant_outlined, tipos: ['bebida', 'proteina', 'carboidrato',  'grao', 'fruta']),
  _ConfigRefeicao(label: 'Janta',         emoji: '🌙', icon: Icons.nightlight_outlined,  tipos: ['bebida', 'proteina', 'carboidrato', 'grao']),
];

String _labelTipo(String tipo) {
  const map = {'bebida': 'Bebida', 'proteina': 'Proteína', 'carboidrato': 'Carboidrato', 'fruta': 'Fruta', 'grao': 'Grão', 'vegetal': 'Vegetal'};
  return map[tipo] ?? tipo;
}

IconData _iconTipo(String tipo) {
  const map = {
    'bebida': Icons.local_drink_outlined, 'proteina': Icons.egg_outlined,
    'carboidrato': Icons.grain, 'fruta': Icons.apple_outlined,
    'grao': Icons.spa_outlined, 'vegetal': Icons.eco_outlined,
  };
  return map[tipo] ?? Icons.restaurant_outlined;
}

class _ApiService {
  static Future<List<UsuarioResumido>> buscarUsuarios(String nome) async {
  try {
    final uri = Uri.parse('$_baseUrl/usuarios?nome=${Uri.encodeComponent(nome)}');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => UsuarioResumido.fromJson(e)).toList();
    } else {
      print("Erro do servidor: ${response.statusCode} - ${response.body}");
      return [];
    }
  } catch (e) {
    print("Erro de conexão: $e");
    return [];
  }
}

  static Future<List<AlimentoOpcao>> buscarAlimentosPorTipo(String tipo) async {
  final uri = Uri.parse('$_baseUrl/alimentos?tipo=${Uri.encodeComponent(tipo.toLowerCase())}');
  final response = await http.get(uri);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => AlimentoOpcao.fromJson(e)).toList();
  }
  return [];
}

  static Future<void> salvarCardapio(Map<String, dynamic> payload) async {
    final uri = Uri.parse('$_baseUrl/cardapios');
    final response = await http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload));
    if (response.statusCode != 200 && response.statusCode != 201) throw Exception('Erro ao salvar cardápio');
  }
}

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

class TelaNovoCardapio extends StatefulWidget {
  const TelaNovoCardapio({super.key});
  @override
  State<TelaNovoCardapio> createState() => _TelaNovoCardapioState();
}

class _TelaNovoCardapioState extends State<TelaNovoCardapio> {
  final _nomeCardapioController = TextEditingController();
  final _buscaUsuarioController = TextEditingController();
  UsuarioResumido? _usuarioSelecionado;
  List<UsuarioResumido> _usuariosEncontrados = [];
  bool _buscandoUsuario = false;
  final Map<int, Map<String, AlimentoOpcao?>> _selecoes = {
    0: {'bebida': null, 'proteina': null, 'carboidrato': null},
    1: {'bebida': null, 'proteina': null, 'carboidrato': null, 'grao': null, 'fruta': null},
    2: {'bebida': null, 'proteina': null, 'carboidrato': null, 'grao': null},
  };
  final Map<String, List<AlimentoOpcao>> _alimentosPorTipo = {};
  final Map<String, bool> _carregandoTipo = {};
  bool _salvando = false;
  int _stepAtual = 0;

  @override
  void initState() {
    super.initState();
    _nomeCardapioController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nomeCardapioController.dispose();
    _buscaUsuarioController.dispose();
    super.dispose();
  }

  Future<void> _buscarUsuarios() async {
    final nome = _buscaUsuarioController.text.trim();
    if (nome.isEmpty) return;
    setState(() => _buscandoUsuario = true);
    try {
      final lista = await _ApiService.buscarUsuarios(nome);
      setState(() => _usuariosEncontrados = lista);
    } catch (_) {
      _mostrarErro('Não foi possível buscar usuários.');
    } finally {
      setState(() => _buscandoUsuario = false);
    }
  }

  Future<void> _carregarAlimentosTipo(String tipo) async {
  if (_alimentosPorTipo.containsKey(tipo)) return;
  setState(() => _carregandoTipo[tipo] = true);
  try {
    final lista = await _ApiService.buscarAlimentosPorTipo(tipo);
    print("DEBUG: Para o tipo $tipo, o servidor retornou ${lista.length} itens."); // ADICIONE ISSO
    setState(() => _alimentosPorTipo[tipo] = lista);
  } finally {
    setState(() => _carregandoTipo[tipo] = false);
  }
}

  void _mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg), backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _mostrarSucesso(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg), backgroundColor: Paleta.verde3,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  bool get _stepAtualCompleto {
    if (_stepAtual == 0) return _usuarioSelecionado != null && _nomeCardapioController.text.trim().isNotEmpty;
    final refeicaoIdx = _stepAtual - 1;
    final slots = _selecoes[refeicaoIdx]!;
    return slots.values.every((v) => v != null);
  }

  void _avancar() {
    if (_stepAtual < 3) {
      setState(() => _stepAtual++);
      final proxIdx = _stepAtual - 1;
      if (proxIdx >= 0 && proxIdx < _refeicoes.length) {
        for (final t in _refeicoes[proxIdx].tipos) _carregarAlimentosTipo(t);
      }
    }
  }

  void _voltar() {
    if (_stepAtual > 0) setState(() => _stepAtual--);
  }

  Future<void> _salvar() async {
    for (int i = 0; i < 3; i++) {
      for (final entry in _selecoes[i]!.entries) {
        if (entry.value == null) {
          _mostrarErro('Selecione todos os itens da ${_refeicoes[i].label}.');
          setState(() => _stepAtual = i + 1);
          return;
        }
      }
    }
    setState(() => _salvando = true);
  try {
    final payload = {
  'nome': _nomeCardapioController.text.trim(),
  'usuario_id': _usuarioSelecionado!.id,

  'cafe':   _selecoes[0]!.map((tipo, alimento) => MapEntry(tipo, alimento!.id)),
  'almoco': _selecoes[1]!.map((tipo, alimento) => MapEntry(tipo, alimento!.id)),
  'janta':  _selecoes[2]!.map((tipo, alimento) => MapEntry(tipo, alimento!.id)),
};
    
    await _ApiService.salvarCardapio(payload);
    _mostrarSucesso('Cardápio salvo com sucesso!');
    if (mounted) Navigator.pop(context);
  } catch (e) {
    print("Erro detalhado: $e");
    _mostrarErro('Erro ao salvar o cardápio. Tente novamente.');
  } finally {
    if (mounted) setState(() => _salvando = false);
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
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                  onTap: () => _stepAtual == 0 ? Navigator.pop(context) : _voltar(),
                  child: Container(
                    width: 44, height: 44,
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
                      Text('APP NUTRIÇÃO', style: TextStyle(color: Paleta.verde2, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                      SizedBox(height: 2),
                      Text('Novo Cardápio', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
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
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: _IndicadorProgresso(stepAtual: _stepAtual),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _stepAtual == 0
                  ? _StepUsuario(
                      key: const ValueKey(0),
                      nomeCardapioController: _nomeCardapioController,
                      buscaController: _buscaUsuarioController,
                      usuariosEncontrados: _usuariosEncontrados,
                      usuarioSelecionado: _usuarioSelecionado,
                      buscando: _buscandoUsuario,
                      onBuscar: _buscarUsuarios,
                      onSelecionar: (u) => setState(() {
                        _usuarioSelecionado = u;
                        _usuariosEncontrados = [];
                        _buscaUsuarioController.text = u.nome;
                      }),
                      onNomeChanged: (_) => setState(() {}),
                    )
                  : _StepRefeicao(
                      key: ValueKey(_stepAtual),
                      config: _refeicoes[_stepAtual - 1],
                      selecoes: _selecoes[_stepAtual - 1]!,
                      alimentosPorTipo: _alimentosPorTipo,
                      carregandoTipo: _carregandoTipo,
                      onSelecionar: (tipo, novoAlimento) {
                        setState(() {
                          final mapaRefeicao = _selecoes[_stepAtual - 1]!;
                          if (mapaRefeicao[tipo]?.id == novoAlimento?.id) {
                            mapaRefeicao[tipo] = null;
                          } else {
                            mapaRefeicao[tipo] = novoAlimento;
                          }
                          });
                        },
                      ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _stepAtualCompleto && !_salvando ? (_stepAtual == 3 ? _salvar : _avancar) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Paleta.verde3,
                  disabledBackgroundColor: const Color(0xFFC8E6C9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _salvando
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(_stepAtual == 3 ? 'Salvar Cardápio' : 'Continuar',
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicadorProgresso extends StatelessWidget {
  final int stepAtual;
  const _IndicadorProgresso({required this.stepAtual});
  @override
  Widget build(BuildContext context) {
    final steps = ['Dados', '☀️ Café', '🍽️ Almoço', '🌙 Janta'];
    return Row(
      children: List.generate(steps.length, (i) {
        final ativo = i == stepAtual;
        final concluido = i < stepAtual;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: concluido || ativo ? Paleta.verde3 : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(steps[i], style: TextStyle(fontSize: 10, fontWeight: ativo ? FontWeight.w700 : FontWeight.w400, color: ativo ? Paleta.verde3 : Paleta.verde2)),
                  ],
                ),
              ),
              if (i < steps.length - 1) const SizedBox(width: 4),
            ],
          ),
        );
      }),
    );
  }
}

class _StepUsuario extends StatelessWidget {
  final TextEditingController nomeCardapioController;
  final TextEditingController buscaController;
  final List<UsuarioResumido> usuariosEncontrados;
  final UsuarioResumido? usuarioSelecionado;
  final bool buscando;
  final VoidCallback onBuscar;
  final ValueChanged<UsuarioResumido> onSelecionar;
  final ValueChanged<String> onNomeChanged;

  const _StepUsuario({super.key, required this.nomeCardapioController, required this.buscaController, required this.usuariosEncontrados, required this.usuarioSelecionado, required this.buscando, required this.onBuscar, required this.onSelecionar, required this.onNomeChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Rotulo(texto: 'Nome do Cardápio'),
          const SizedBox(height: 8),
          TextField(controller: nomeCardapioController, onChanged: onNomeChanged, style: const TextStyle(color: Colors.black87, fontSize: 14), decoration: _inputDecoration('Ex: Cardápio Semana 1', Icons.edit_note_outlined)),
          const SizedBox(height: 24),
          _Rotulo(texto: 'Usuário'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TextField(controller: buscaController, onSubmitted: (_) => onBuscar(), style: const TextStyle(color: Colors.black87, fontSize: 14), decoration: _inputDecoration('Buscar usuário pelo nome...', Icons.person_search_outlined))),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onBuscar,
                child: Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(color: Paleta.verde3, borderRadius: BorderRadius.circular(12)),
                  child: buscando
                      ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.search, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
          if (usuarioSelecionado != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12), border: Border.all(color: Paleta.verde3)),
              child: Row(children: [
                const Icon(Icons.check_circle_outline, color: Paleta.verde3, size: 20),
                const SizedBox(width: 8),
                Text(usuarioSelecionado!.nome, style: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.w600, fontSize: 14)),
              ]),
            ),
          ],
          if (usuariosEncontrados.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC8E6C9))),
              child: Column(
                children: usuariosEncontrados.map((u) {
                  final isLast = u == usuariosEncontrados.last;
                  return Column(children: [
                    ListTile(
                      dense: true,
                      leading: Container(width: 34, height: 34, decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle), child: const Icon(Icons.person_outline, color: Paleta.verde3, size: 18)),
                      title: Text(u.nome, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
                      onTap: () => onSelecionar(u),
                    ),
                    if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
                  ]);
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepRefeicao extends StatelessWidget {
  final _ConfigRefeicao config;
  final Map<String, AlimentoOpcao?> selecoes;
  final Map<String, List<AlimentoOpcao>> alimentosPorTipo;
  final Map<String, bool> carregandoTipo;
  final void Function(String tipo, AlimentoOpcao? alimento) onSelecionar;

  const _StepRefeicao({super.key, required this.config, required this.selecoes, required this.alimentosPorTipo, required this.carregandoTipo, required this.onSelecionar});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)), child: Icon(config.icon, color: Paleta.verde3, size: 22)),
            const SizedBox(width: 10),
            Text(config.label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
          ]),
          const SizedBox(height: 6),
          Text('Selecione 1 opção de cada tipo abaixo', style: TextStyle(fontSize: 12, color: Paleta.verde2)),
          const SizedBox(height: 20),
          ...config.tipos.map((tipo) => _SlotTipo(
            tipo: tipo, selecionado: selecoes[tipo],
            opcoes: alimentosPorTipo[tipo] ?? [], carregando: carregandoTipo[tipo] ?? false,
            onSelecionar: (a) => onSelecionar(tipo, a),
          )),
        ],
      ),
    );
  }
}

class _SlotTipo extends StatelessWidget {
  final String tipo;
  final AlimentoOpcao? selecionado;
  final List<AlimentoOpcao> opcoes;
  final bool carregando;
  final ValueChanged<AlimentoOpcao?> onSelecionar;

  const _SlotTipo({required this.tipo, required this.selecionado, required this.opcoes, required this.carregando, required this.onSelecionar});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selecionado != null ? Paleta.verde3 : const Color(0xFFC8E6C9), width: selecionado != null ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(color: Color(0xFFE8F5E9), borderRadius: BorderRadius.vertical(top: Radius.circular(11))),
            child: Row(children: [
              Icon(_iconTipo(tipo), color: Paleta.verde3, size: 16),
              const SizedBox(width: 6),
              Text(_labelTipo(tipo), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
              const Spacer(),
              if (selecionado != null) const Icon(Icons.check_circle, color: Paleta.verde3, size: 16),
            ]),
          ),
          if (carregando)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Paleta.verde3, strokeWidth: 2))))
          else if (opcoes.isEmpty)
            Padding(padding: const EdgeInsets.all(14), child: Text('Nenhum alimento cadastrado para este tipo.', style: TextStyle(fontSize: 12, color: Paleta.verde2)))
          else
            Padding(
              padding: const EdgeInsets.all(10),
              child: Wrap(
                spacing: 8, runSpacing: 8,
                children: opcoes.map((a) {
                  final sel = selecionado?.id == a.id;
                  return GestureDetector(
                    onTap: () => onSelecionar(sel ? null : a),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? Paleta.verde3 : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: sel ? Paleta.verde3 : const Color(0xFFC8E6C9)),
                      ),
                      child: Text(a.nome, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? Colors.white : const Color(0xFF1B5E20))),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _Rotulo extends StatelessWidget {
  final String texto;
  const _Rotulo({required this.texto});
  @override
  Widget build(BuildContext context) => Text(texto, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20)));
}

InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
  hintText: hint, hintStyle: TextStyle(color: Paleta.verde2, fontSize: 13),
  prefixIcon: Icon(icon, color: Paleta.verde2, size: 20),
  filled: true, fillColor: const Color(0xFFE8F5E9),
  contentPadding: const EdgeInsets.symmetric(vertical: 12),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
);