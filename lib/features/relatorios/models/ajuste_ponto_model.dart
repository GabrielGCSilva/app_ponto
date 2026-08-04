class AjustePonto {
  final String funcionarioId;
  final DateTime data;
  final String evento; // "FALTA" ou "FOLGA"
  final String? observacao;
  final String criadoPor;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  AjustePonto({
    required this.funcionarioId,
    required this.data,
    required this.evento,
    this.observacao,
    required this.criadoPor,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  Map<String, dynamic> toFirestore() => {
    'funcionarioId': funcionarioId,
    'data': data.toIso8601String(),
    'evento': evento,
    'observacao': observacao,
    'criadoPor': criadoPor,
    'criadoEm': criadoEm.toIso8601String(),
    'atualizadoEm': atualizadoEm.toIso8601String(),
  };

  factory AjustePonto.fromFirestore(Map<String, dynamic> data, String id) {
    return AjustePonto(
      funcionarioId: data['funcionarioId'] ?? '',
      data: DateTime.parse(data['data']),
      evento: data['evento'] ?? '',
      observacao: data['observacao'],
      criadoPor: data['criadoPor'] ?? '',
      criadoEm: DateTime.parse(data['criadoEm']),
      atualizadoEm: DateTime.parse(data['atualizadoEm']),
    );
  }
}