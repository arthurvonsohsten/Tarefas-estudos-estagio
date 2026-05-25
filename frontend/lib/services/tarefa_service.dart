import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/tarefa.dart';

const String _baseUrl = 'http://localhost:5108/api/tarefas';

class TarefaService {
  Future<List<Tarefa>> listar() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(response.body);
      return dados.map((t) => Tarefa.fromJson(t)).toList();
    }
    throw Exception('Erro ao carregar tarefas');
  }

  Future<void> criar(String titulo, {DateTime? prazo}) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'titulo': titulo,
        'concluida': false,
        'prazo': prazo?.toIso8601String(),
      }),
    );
    if (response.statusCode != 201) {
      final msg =
          response.body.isNotEmpty ? response.body : 'Erro ao criar tarefa';
      throw Exception(msg);
    }
  }

  Future<void> atualizar(Tarefa tarefa) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${tarefa.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(tarefa.toJson()),
    );
    if (response.statusCode != 204) {
      throw Exception('Erro ao atualizar tarefa');
    }
  }

  Future<void> deletar(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 204) {
      throw Exception('Erro ao deletar tarefa');
    }
  }
}
