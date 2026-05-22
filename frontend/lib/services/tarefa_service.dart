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

  Future<void> criar(String titulo) async {
    await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'titulo': titulo, 'concluida': false}),
    );
  }

  Future<void> atualizar(Tarefa tarefa) async {
    await http.put(
      Uri.parse('$_baseUrl/${tarefa.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'titulo': tarefa.titulo, 'concluida': tarefa.concluida}),
    );
  }

  Future<void> deletar(int id) async {
    await http.delete(Uri.parse('$_baseUrl/$id'));
  }
}
