class Chamado {
  int? id;
  String titulo;
  String descricao;
  String categoria;
  String prioridade;
  String bairro;
  String responsavel;
  String status;
  String data;
  List<String> imagens;
  double latitude;
  double longitude;
  bool favorito;
  bool sincronizado;
  String origem;

  Chamado({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.prioridade,
    required this.bairro,
    required this.responsavel,
    required this.status,
    required this.data,
    required this.imagens,
    this.latitude = -23.5505,
    this.longitude = -46.6333,
    this.favorito = false,
    this.sincronizado = false,
    this.origem = 'app',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'categoria': categoria,
      'prioridade': prioridade,
      'bairro': bairro,
      'responsavel': responsavel,
      'status': status,
      'data': data,
      'imagens': imagens.where((e) => e.trim().isNotEmpty).join('|'),
      'latitude': latitude,
      'longitude': longitude,
      'favorito': favorito ? 1 : 0,
      'sincronizado': sincronizado ? 1 : 0,
      'origem': origem,
    };
  }

  factory Chamado.fromMap(Map<String, dynamic> map) {
    final imagensRaw = (map['imagens'] ?? '').toString();

    return Chamado(
      id: map['id'] as int?,
      titulo: (map['titulo'] ?? '').toString(),
      descricao: (map['descricao'] ?? '').toString(),
      categoria: (map['categoria'] ?? '').toString(),
      prioridade: (map['prioridade'] ?? '').toString(),
      bairro: (map['bairro'] ?? '').toString(),
      responsavel: (map['responsavel'] ?? '').toString(),
      status: (map['status'] ?? '').toString(),
      data: (map['data'] ?? '').toString(),
      imagens: imagensRaw.isEmpty
          ? []
          : imagensRaw
              .split(imagensRaw.contains('|') ? '|' : ',')
              .where((e) => e.trim().isNotEmpty)
              .toList(),
      latitude: (map['latitude'] as num?)?.toDouble() ?? -23.5505,
      longitude: (map['longitude'] as num?)?.toDouble() ?? -46.6333,
      favorito: (map['favorito'] ?? 0) == 1,
      sincronizado: (map['sincronizado'] ?? 0) == 1,
      origem: (map['origem'] ?? 'app').toString(),
    );
  }
}
