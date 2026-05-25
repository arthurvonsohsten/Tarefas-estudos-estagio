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
      _mostrarErro('Não foi possível conectar ao servidor');
    } finally {
      setState(() => carregando = false);
    }
  }

  Future<void> _alternarConcluida(Tarefa tarefa) async {
    tarefa.concluida = !tarefa.concluida;
    try {
      await _service.atualizar(tarefa);
      carregarTarefas();
    } catch (e) {
      tarefa.concluida = !tarefa.concluida;
      _mostrarErro('Erro ao atualizar tarefa');
    }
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
      try {
        await _service.deletar(id);
        carregarTarefas();
      } catch (e) {
        _mostrarErro('Erro ao deletar tarefa');
      }
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _mostrarDialogTarefa({Tarefa? tarefa}) {
    final editando = tarefa != null;
    final tituloController = TextEditingController(text: tarefa?.titulo ?? '');
    DateTime? prazoSelecionado = tarefa?.prazo;
    String? erroTitulo;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(editando ? 'Editar Tarefa' : 'Nova Tarefa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tituloController,
                decoration: InputDecoration(
                  hintText: 'Digite o título',
                  errorText: erroTitulo,
                ),
                autofocus: true,
                onChanged: (_) {
                  if (erroTitulo != null) {
                    setStateDialog(() => erroTitulo = null);
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      prazoSelecionado != null
                          ? 'Prazo: ${_formatarData(prazoSelecionado!)}'
                          : 'Sem prazo definido',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: prazoSelecionado ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setStateDialog(() => prazoSelecionado = picked);
                      }
                    },
                    child: const Text('Escolher'),
                  ),
                  if (prazoSelecionado != null)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () =>
                          setStateDialog(() => prazoSelecionado = null),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () async {
                final titulo = tituloController.text.trim();
                if (titulo.isEmpty) {
                  setStateDialog(() => erroTitulo = 'O título é obrigatório');
                  return;
                }
                Navigator.pop(context);
                try {
                  if (editando) {
                    tarefa.titulo = titulo;
                    tarefa.prazo = prazoSelecionado;
                    await _service.atualizar(tarefa);
                  } else {
                    await _service.criar(titulo, prazo: prazoSelecionado);
                  }
                  carregarTarefas();
                } catch (e) {
                  _mostrarErro('Erro ao salvar tarefa');
                }
              },
              child: Text(editando ? 'Salvar' : 'Criar'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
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
                ButtonSegment(
                    value: Filtro.pendentes, label: Text('Pendentes')),
                ButtonSegment(
                    value: Filtro.concluidas, label: Text('Concluídas')),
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
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16),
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
