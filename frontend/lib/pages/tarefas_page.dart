import 'package:flutter/material.dart';
import '../models/tarefa.dart';
import '../services/tarefa_service.dart';
import '../widgets/tarefa_card.dart';

enum Filtro { todas, pendentes, concluidas }

class TarefasPage extends StatefulWidget {
  const TarefasPage({super.key});

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  final _service = TarefaService();
  List<Tarefa> tarefas = [];
  bool carregando = true;
  Filtro filtroAtual = Filtro.todas;

  List<Tarefa> get tarefasFiltradas => switch (filtroAtual) {
        Filtro.todas => tarefas,
        Filtro.pendentes => tarefas.where((t) => !t.concluida).toList(),
        Filtro.concluidas => tarefas.where((t) => t.concluida).toList(),
      };

  @override
  void initState() {
    super.initState();
    carregarTarefas();
  }

  Future<void> carregarTarefas() async {
    try {
      final lista = await _service.listar();
      setState(() => tarefas = lista);
    } catch (e) {
      debugPrint('Erro ao carregar tarefas: $e');
    } finally {
      setState(() => carregando = false);
    }
  }

  Future<void> _alternarConcluida(Tarefa tarefa) async {
    tarefa.concluida = !tarefa.concluida;
    await _service.atualizar(tarefa);
    carregarTarefas();
  }

  Future<void> _confirmarDelete(int id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar tarefa'),
        content: const Text('Tem certeza que deseja deletar esta tarefa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deletar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await _service.deletar(id);
      carregarTarefas();
    }
  }

  void _mostrarDialogTarefa({Tarefa? tarefa}) {
    String titulo = tarefa?.titulo ?? '';
    final editando = tarefa != null;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(editando ? 'Editar Tarefa' : 'Nova Tarefa'),
        content: TextFormField(
          initialValue: titulo,
          onChanged: (value) => titulo = value,
          decoration: const InputDecoration(hintText: 'Digite o título'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (titulo.trim().isNotEmpty) {
                Navigator.pop(context);
                if (editando) {
                  tarefa.titulo = titulo.trim();
                  await _service.atualizar(tarefa);
                } else {
                  await _service.criar(titulo.trim());
                }
                carregarTarefas();
              }
            },
            child: Text(editando ? 'Salvar' : 'Criar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = tarefasFiltradas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Tarefas'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<Filtro>(
              segments: const [
                ButtonSegment(value: Filtro.todas, label: Text('Todas')),
                ButtonSegment(value: Filtro.pendentes, label: Text('Pendentes')),
                ButtonSegment(value: Filtro.concluidas, label: Text('Concluídas')),
              ],
              selected: {filtroAtual},
              onSelectionChanged: (value) =>
                  setState(() => filtroAtual = value.first),
            ),
          ),
          Expanded(
            child: carregando
                ? const Center(child: CircularProgressIndicator())
                : lista.isEmpty
                    ? Center(
                        child: Text(
                          filtroAtual == Filtro.todas
                              ? 'Nenhuma tarefa ainda.\nClique em + para adicionar!'
                              : 'Nenhuma tarefa aqui.',
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: lista.length,
                        itemBuilder: (context, index) {
                          final t = lista[index];
                          return TarefaCard(
                            tarefa: t,
                            onToggle: () => _alternarConcluida(t),
                            onDelete: () => _confirmarDelete(t.id),
                            onEdit: () => _mostrarDialogTarefa(tarefa: t),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogTarefa(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
