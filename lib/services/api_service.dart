import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app_nutricao/telas/pasta_cadastro_alimentos/criar_cardapio.dart';
import 'package:app_nutricao/model/model_cardapio.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:3000';

  static Future<bool> validarLogin(String email, String senha) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'senha': senha}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Erro no login: $e");
      return false;
    }
  }

static Future<List<UsuarioResumido>> buscarUsuarios(String nome) async {
  try {
    final nomeLimpo = nome.trim(); 
    
    final uri = Uri.parse('$_baseUrl/usuarios?nome=${Uri.encodeComponent(nomeLimpo)}');
    
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => UsuarioResumido.fromJson(e)).toList();
    }
    return [];
  } catch (e) {
    print("Erro na busca: $e");
    return [];
  }
}

static Future<List<AlimentoOpcao>> buscarAlimentosPorTipo(String tipo) async {

  final uri = Uri.parse('$_baseUrl/alimentos?tipo=${Uri.encodeComponent(tipo)}');
  final response = await http.get(uri);
  
  if (response.statusCode == 200) {
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => AlimentoOpcao.fromJson(e)).toList();
  }
  return [];
}

static Future<bool> salvarCardapio(Map<String, dynamic> payload) async {
    try {
      final uri = Uri.parse('$_baseUrl/cardapios');
      
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print("Erro do servidor ao salvar: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("Erro de conexão ao salvar: $e");
      return false;
    }
  }

static Future<List<Cardapio>> buscarCardapios(String nome) async {
  try {
    final nomeLimpo = nome.trim();
    final uri = Uri.parse('$_baseUrl/cardapios?nome_cardapio=${Uri.encodeComponent(nomeLimpo)}');
    
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Cardapio.fromJson(e)).toList();
    }
    return [];
  } catch (e) {
    print("Erro ao buscar cardápios: $e");
    return [];
  }
}

}