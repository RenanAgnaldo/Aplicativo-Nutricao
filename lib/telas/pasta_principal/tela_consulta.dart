import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:app_nutricao/paleta.dart';
import 'package:app_nutricao/model/model_cardapio.dart';
import 'package:app_nutricao/telas/pasta_login/tela_login.dart';

const String _baseUrl = 'http://localhost:3000';

class Usuario {
  final String nome;
  final String fotoCaminho;
  final DateTime dataNascimento;

  const Usuario({required this.nome, required this.fotoCaminho, required this.dataNascimento});

  int get idade {
    final hoje = DateTime.now();
    int anos = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) anos--;
    return anos;
  }

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        nome: json['nome'] as String,
        fotoCaminho: json['foto'] as String? ?? '',
        dataNascimento: DateTime.parse(json['data_nascimento'] as String),
      );

  String toTexto() =>
      '👤 *${nome}*\n• Idade: $idade anos\n• Nascimento: ${dataNascimento.day.toString().padLeft(2, '0')}/${dataNascimento.month.toString().padLeft(2, '0')}/${dataNascimento.year}';
}

class Alimento {
  final String nome, fotoCaminho, categoria, tipo;
  const Alimento({required this.nome, required this.fotoCaminho, required this.categoria, required this.tipo});
  factory Alimento.fromJson(Map<String, dynamic> json) => Alimento(
        nome: json['nome'] as String, fotoCaminho: json['foto'] as String? ?? '',
        categoria: json['refeicao'] as String? ?? '', tipo: json['tipo'] as String,
      );

  String toTexto() =>
      '🥗 *${nome}*\n• Categoria: $categoria\n• Tipo: $tipo';
}

class _ApiService {
  static Future<List<Usuario>> buscarUsuarios(String nome) async {
    final uri = Uri.parse('$_baseUrl/usuarios?nome=${Uri.encodeComponent(nome)}');
    final response = await http.get(uri);
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => Usuario.fromJson(e)).toList();
    throw Exception('Erro ao buscar usuários: ${response.statusCode}');
  }

  static Future<List<Alimento>> buscarAlimentos(String nome) async {
    final uri = Uri.parse('$_baseUrl/alimentos?nome=${Uri.encodeComponent(nome)}');
    final response = await http.get(uri);
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => Alimento.fromJson(e)).toList();
    throw Exception('Erro ao buscar alimentos: ${response.statusCode}');
  }

  static Future<List<Cardapio>> buscarCardapios(String nome) async {
    final uri = Uri.parse('$_baseUrl/cardapios?nome_cardapio=${Uri.encodeComponent(nome)}');
    final response = await http.get(uri);
    if (response.statusCode == 200) return (jsonDecode(response.body) as List).map((e) => Cardapio.fromJson(e)).toList();
    throw Exception('Erro ao buscar cardápios: ${response.statusCode}');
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

Future<void> _abrirWhatsApp(String texto) async {
  final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(texto)}');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> _abrirEmail(String texto, String assunto) async {
  final uri = Uri(
    scheme: 'mailto',
    query: 'subject=${Uri.encodeComponent(assunto)}&body=${Uri.encodeComponent(texto)}',
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

void _mostrarOpcoes(BuildContext context, String texto, String titulo) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _BottomSheetCompartilhar(
      texto: texto,
      titulo: titulo,
      onCopiar: () {
        Clipboard.setData(ClipboardData(text: texto));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Copiado para a área de transferência!'),
          backgroundColor: Paleta.verde3,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      },
      onWhatsApp: () { Navigator.pop(context); _abrirWhatsApp(texto); },
      onEmail: () { Navigator.pop(context); _abrirEmail(texto, titulo); },
    ),
  );
}

class _BottomSheetCompartilhar extends StatelessWidget {
  final String texto, titulo;
  final VoidCallback onCopiar, onWhatsApp, onEmail;
  const _BottomSheetCompartilhar({required this.texto, required this.titulo, required this.onCopiar, required this.onWhatsApp, required this.onEmail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFC8E6C9), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Compartilhar "$titulo"',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20)),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _OpcaoShare(icon: Icons.message_rounded,  label: 'WhatsApp', cor: const Color(0xFF25D366), onTap: onWhatsApp),
              _OpcaoShare(icon: Icons.email_outlined,   label: 'E-mail',   cor: Paleta.verde2,            onTap: onEmail),
              _OpcaoShare(icon: Icons.copy_outlined,    label: 'Copiar',   cor: const Color(0xFF388E3C),  onTap: onCopiar),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpcaoShare extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color cor;
  final VoidCallback onTap;
  const _OpcaoShare({required this.icon, required this.label, required this.cor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: 54, height: 54,
          decoration: BoxDecoration(color: Paleta.verde3, shape: BoxShape.circle, border: Border.all(color: Paleta.verde3)),
          child: Icon(icon, color: cor, size: 24),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 11, color: cor, fontWeight: FontWeight.w500)),
      ]),
    ),
    );
  }
}

class TelaConsulta extends StatefulWidget {
  const TelaConsulta({super.key});
  @override
  State<TelaConsulta> createState() => _TelaConsultaState();
}

class _TelaConsultaState extends State<TelaConsulta> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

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
                      Text('Consulta e Compartilhar', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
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
          Container(
            margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(color: Paleta.verde3, borderRadius: BorderRadius.circular(10)),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: Paleta.verde3,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: '👤  Usuário'),
                Tab(text: '🥗  Alimento'),
                Tab(text: '📋  Cardápio'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_AbaUsuario(), _AbaAlimento(), _AbaCardapio()],
            ),
          ),
        ],
      ),
    );
  }
}

class _AbaUsuario extends StatefulWidget {
  const _AbaUsuario();
  @override
  State<_AbaUsuario> createState() => _AbaUsuarioState();
}

class _AbaUsuarioState extends State<_AbaUsuario> {
  final _controller = TextEditingController();
  List<Usuario> _resultados = [];
  bool _carregando = false;
  String? _erro;
  bool _buscou = false;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _buscar() async {
    final nome = _controller.text.trim();
    if (nome.isEmpty) return;
    setState(() { _carregando = true; _erro = null; _buscou = true; });
    try {
      final resultados = await _ApiService.buscarUsuarios(nome);
      setState(() { _resultados = resultados; });
    } catch (e) {
      setState(() { _erro = 'Não foi possível buscar os usuários.'; });
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CampoBusca(controller: _controller, hint: 'Buscar usuário pelo nome...', onBuscar: _buscar),
        Expanded(
          child: _carregando ? const _Carregando()
              : _erro != null ? _ErroWidget(mensagem: _erro!)
              : !_buscou ? const _Instrucao(mensagem: 'Digite um nome para buscar usuários')
              : _resultados.isEmpty ? const _EmptyState(mensagem: 'Nenhum usuário encontrado')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: _resultados.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => _CardUsuario(
                    usuario: _resultados[i],
                    onCompartilhar: () => _mostrarOpcoes(ctx, _resultados[i].toTexto(), _resultados[i].nome),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AbaAlimento extends StatefulWidget {
  const _AbaAlimento();
  @override
  State<_AbaAlimento> createState() => _AbaAlimentoState();
}

class _AbaAlimentoState extends State<_AbaAlimento> {
  final _controller = TextEditingController();
  List<Alimento> _resultados = [];
  bool _carregando = false;
  String? _erro;
  bool _buscou = false;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _buscar() async {
    final nome = _controller.text.trim();
    if (nome.isEmpty) return;
    setState(() { _carregando = true; _erro = null; _buscou = true; });
    try {
      final resultados = await _ApiService.buscarAlimentos(nome);
      setState(() { _resultados = resultados; });
    } catch (e) {
      setState(() { _erro = 'Não foi possível buscar os alimentos.'; });
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CampoBusca(controller: _controller, hint: 'Buscar alimento pelo nome...', onBuscar: _buscar),
        Expanded(
          child: _carregando ? const _Carregando()
              : _erro != null ? _ErroWidget(mensagem: _erro!)
              : !_buscou ? const _Instrucao(mensagem: 'Digite um nome para buscar alimentos')
              : _resultados.isEmpty ? const _EmptyState(mensagem: 'Nenhum alimento encontrado')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: _resultados.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => _CardAlimento(
                    alimento: _resultados[i],
                    onCompartilhar: () => _mostrarOpcoes(ctx, _resultados[i].toTexto(), _resultados[i].nome),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AbaCardapio extends StatefulWidget {
  const _AbaCardapio();
  @override
  State<_AbaCardapio> createState() => _AbaCardapioState();
}

class _AbaCardapioState extends State<_AbaCardapio> {
  final _controller = TextEditingController();
  List<Cardapio> _resultados = [];
  bool _carregando = false;
  String? _erro;
  bool _buscou = false;

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _buscar() async {
    final nome = _controller.text.trim();
    if (nome.isEmpty) return;
    setState(() { _carregando = true; _erro = null; _buscou = true; });
    try {
      final resultados = await _ApiService.buscarCardapios(nome);
      setState(() { _resultados = resultados; });
    } catch (e, stackTrace) {
      print('ERRO AO BUSCAR CARDÁPIOS');
      print(e);
      print(stackTrace);
      setState(() { _erro = 'Não foi possível buscar os cardápios.'; });
    } finally {
      setState(() { _carregando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CampoBusca(controller: _controller, hint: 'Buscar cardápio pelo nome salvo...', onBuscar: _buscar),
        Expanded(
          child: _carregando ? const _Carregando()
              : _erro != null ? _ErroWidget(mensagem: _erro!)
              : !_buscou ? const _Instrucao(mensagem: 'Digite o nome do cardápio para buscar o cardápio')
              : _resultados.isEmpty ? const _EmptyState(mensagem: 'Nenhum cardápio encontrado')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: _resultados.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => _CardCardapio(
                    cardapio: _resultados[i],
                    onCompartilhar: () => _mostrarOpcoes(ctx, _resultados[i].toTexto(), _resultados[i].nomeCardapio),
                  ),
                ),
        ),
      ],
    );
  }
}

class _CampoBusca extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onBuscar;
  const _CampoBusca({required this.controller, required this.hint, required this.onBuscar});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: (_) => onBuscar(),
              style: const TextStyle(color: Colors.black, fontSize: 14),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: Paleta.verde2, fontSize: 13),
                prefixIcon: Icon(Icons.search, color: Paleta.verde2, size: 20),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (_, value, __) => value.text.isNotEmpty
                      ? IconButton(icon: Icon(Icons.close, color: Paleta.verde2, size: 18), onPressed: () => controller.clear())
                      : const SizedBox.shrink(),
                ),
                filled: true, fillColor: const Color(0xFFE8F5E9),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onBuscar,
            child: Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: Paleta.verde3, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.search, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardUsuario extends StatelessWidget {
  final Usuario usuario;
  final VoidCallback onCompartilhar;
  const _CardUsuario({required this.usuario, required this.onCompartilhar});

  @override
  Widget build(BuildContext context) {
    final fotoUrl = usuario.fotoCaminho.isNotEmpty
        ? 'http://localhost:3000/${usuario.fotoCaminho}'
        : '';

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC8E6C9))),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: fotoUrl.isNotEmpty
                ? Image.network(
                    fotoUrl, width: 56, height: 56, fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null ? child
                        : Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(40)), child: const Center(child: CircularProgressIndicator(color: Paleta.verde3, strokeWidth: 2))),
                    errorBuilder: (_, __, ___) => Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(40)), child: const Icon(Icons.person_outline, color: Paleta.verde3, size: 28)),
                  )
                : Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(40)), child: const Icon(Icons.person_outline, color: Paleta.verde3, size: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(usuario.nome, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.cake_outlined, color: Paleta.verde2, size: 14),
                    const SizedBox(width: 4),
                    Text('${usuario.idade} anos', style: TextStyle(fontSize: 12, color: Paleta.verde2)),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today_outlined, color: Paleta.verde2, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${usuario.dataNascimento.day.toString().padLeft(2, '0')}/${usuario.dataNascimento.month.toString().padLeft(2, '0')}/${usuario.dataNascimento.year}',
                      style: TextStyle(fontSize: 12, color: Paleta.verde2),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Paleta.verde3, size: 20),
            onPressed: onCompartilhar,
          ),
        ],
      ),
    );
  }
}

class _CardAlimento extends StatelessWidget {
  final Alimento alimento;
  final VoidCallback onCompartilhar;
  const _CardAlimento({required this.alimento, required this.onCompartilhar});

  @override
  Widget build(BuildContext context) {
    final fotoUrl = alimento.fotoCaminho.isNotEmpty
        ? 'http://localhost:3000/${alimento.fotoCaminho}'
        : '';

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC8E6C9))),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: fotoUrl.isNotEmpty
                ? Image.network(
                    fotoUrl, width: 56, height: 56, fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null ? child
                        : Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)), child: const Center(child: CircularProgressIndicator(color: Paleta.verde3, strokeWidth: 2))),
                    errorBuilder: (_, __, ___) => Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.lunch_dining_outlined, color: Paleta.verde3, size: 28)),
                  )
                : Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.lunch_dining_outlined, color: Paleta.verde3, size: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alimento.nome, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
                const SizedBox(height: 6),
                Row(children: [
                  _Chip(label: alimento.categoria, icon: Icons.category_outlined),
                  const SizedBox(width: 8),
                  _Chip(label: alimento.tipo, icon: Icons.label_outline),
                ]),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Paleta.verde3, size: 20),
            onPressed: onCompartilhar,
          ),
        ],
      ),
    );
  }
}

class _CardCardapio extends StatelessWidget {
  final Cardapio cardapio;
  final VoidCallback onCompartilhar;
  const _CardCardapio({required this.cardapio, required this.onCompartilhar});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC8E6C9))),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(cardapio.nomeCardapio, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Paleta.verde3)),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Paleta.verde3, size: 20),
                onPressed: onCompartilhar,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const Divider(),
          Row(children: [
            const Icon(Icons.person_outline, color: Paleta.verde2, size: 16),
            const SizedBox(width: 8),
            Text('Criado por: ${cardapio.nomeUsuario}', style: TextStyle(fontSize: 12, color: Paleta.verde2)),
          ]),
          const SizedBox(height: 14),
          _RefeicaoItem(icon: Icons.wb_sunny_outlined, label: 'Café', descricao: cardapio.cafe),
          const SizedBox(height: 8),
          _RefeicaoItem(icon: Icons.restaurant_outlined, label: 'Almoço', descricao: cardapio.almoco),
          const SizedBox(height: 8),
          _RefeicaoItem(icon: Icons.nightlight_outlined, label: 'Janta', descricao: cardapio.janta),
        ],
      ),
    );
  }
}

class _RefeicaoItem extends StatelessWidget {
  final IconData icon;
  final String label, descricao;
  const _RefeicaoItem({required this.icon, required this.label, required this.descricao});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Paleta.verde3, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(children: [
              TextSpan(text: '$label: ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1B5E20))),
              TextSpan(text: descricao, style: TextStyle(fontSize: 12, color: Paleta.verde2)),
            ]),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: Paleta.verde3),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Paleta.verde3, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _Carregando extends StatelessWidget {
  const _Carregando();
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator(color: Paleta.verde3));
}

class _ErroWidget extends StatelessWidget {
  final String mensagem;
  const _ErroWidget({required this.mensagem});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.wifi_off_outlined, color: Paleta.verde2, size: 48),
    const SizedBox(height: 12),
    Text(mensagem, style: TextStyle(color: Paleta.verde2, fontSize: 14)),
  ]));
}

class _EmptyState extends StatelessWidget {
  final String mensagem;
  const _EmptyState({required this.mensagem});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.search_off_outlined, color: Paleta.verde2, size: 48),
    const SizedBox(height: 12),
    Text(mensagem, style: TextStyle(color: Paleta.verde2, fontSize: 14)),
  ]));
}

class _Instrucao extends StatelessWidget {
  final String mensagem;
  const _Instrucao({required this.mensagem});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.manage_search_outlined, color: Paleta.verde2, size: 48),
    const SizedBox(height: 12),
    Text(mensagem, style: TextStyle(color: Paleta.verde2, fontSize: 14), textAlign: TextAlign.center),
  ]));
}