class Tarefa {
  final int id;
  String titulo;
  bool concluida;
  final DateTime criadoEm;
  DateTime? prazo;

  Tarefa({
    required this.id,
    required this.titulo,
    required this.concluida,
    required this.criadoEm,
    this.prazo,
  });

  factory Tarefa.fromJson(Map<String, dynamic> json) {
    return Tarefa(
      id: json['id'],
      titulo: json['titulo'],
      concluida: json['concluida'],
      criadoEm: DateTime.parse(json['criadoEm']),
      prazo: json['prazo'] != null ? DateTime.parse(json['prazo']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'concluida': concluida,
        'prazo': prazo?.toIso8601String(),
      };
}
