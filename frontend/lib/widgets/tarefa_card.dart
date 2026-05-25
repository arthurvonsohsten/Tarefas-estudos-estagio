import 'package:flutter/material.dart';
import '../models/tarefa.dart';

class TarefaCard extends StatelessWidget {
  final Tarefa tarefa;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TarefaCard({
    super.key,
    required this.tarefa,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  @override
  Widget build(BuildContext context) {
    final prazoVencido = tarefa.prazo != null &&
        tarefa.prazo!.isBefore(DateTime.now()) &&
        !tarefa.concluida;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Checkbox(
          value: tarefa.concluida,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          tarefa.titulo,
          style: TextStyle(
            decoration: tarefa.concluida ? TextDecoration.lineThrough : null,
            color: tarefa.concluida ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Criado em: ${_formatarData(tarefa.criadoEm.toLocal())}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            if (tarefa.prazo != null)
              Text(
                'Prazo: ${_formatarData(tarefa.prazo!.toLocal())}',
                style: TextStyle(
                  fontSize: 11,
                  color: prazoVencido ? Colors.red : Colors.grey,
                  fontWeight:
                      prazoVencido ? FontWeight.bold : FontWeight.normal,
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blue),
              tooltip: 'Editar',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Deletar',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
