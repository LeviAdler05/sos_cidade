import 'package:flutter/material.dart';

import '../models/chamado.dart';
import '../repositories/chamado_repository.dart';
import '../services/api_service.dart';

class ChamadoProvider extends ChangeNotifier {
  final ChamadoRepository _repository = ChamadoRepository();
  final ApiService _apiService = ApiService();

  List<Chamado> chamados = [];
  List<String> notificacoes = [];
  String? usuarioLogado;
  bool carregandoApi = false;
  bool modoOffline = true;

  ChamadoProvider() {
    carregarChamados();
  }

  Future<void> carregarChamados() async {
    chamados = await _repository.getChamados();
    notifyListeners();
  }

  bool get autenticado => usuarioLogado != null;

  int get totalCriticos =>
      chamados.where((e) => _prioridadeCritica(e.prioridade)).length;

  int get totalFavoritos => chamados.where((e) => e.favorito).length;

  int get totalPendentesSync =>
      chamados.where((e) => !e.sincronizado).length;

  Map<String, int> get statusResumo => {
        'Aberto': chamados.where((e) => e.status == 'aberto').length,
        'Andamento': chamados.where((e) => e.status == 'em andamento').length,
        'Concluído': chamados.where((e) => _statusConcluido(e.status)).length,
        'Crítico': totalCriticos,
      };

  Map<String, int> get chamadosPorCategoria {
    final resumo = <String, int>{};
    for (final chamado in chamados) {
      resumo[chamado.categoria] = (resumo[chamado.categoria] ?? 0) + 1;
    }
    return resumo;
  }

  List<MapEntry<String, int>> get rankingBairros {
    final resumo = <String, int>{};
    for (final chamado in chamados) {
      final bairro =
          chamado.bairro.trim().isEmpty ? 'Não informado' : chamado.bairro;
      resumo[bairro] = (resumo[bairro] ?? 0) + 1;
    }

    final ranking = resumo.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ranking;
  }

  List<String> get bairros {
    final itens = chamados
        .map((e) => e.bairro.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return itens;
  }

  List<Chamado> filtrarChamados({
    String pesquisa = '',
    String bairro = 'Todos',
    bool apenasFavoritos = false,
  }) {
    final termo = pesquisa.toLowerCase();

    return chamados.where((chamado) {
      final combinaPesquisa = termo.isEmpty ||
          chamado.titulo.toLowerCase().contains(termo) ||
          chamado.descricao.toLowerCase().contains(termo) ||
          chamado.categoria.toLowerCase().contains(termo);
      final combinaBairro = bairro == 'Todos' || chamado.bairro == bairro;
      final combinaFavorito = !apenasFavoritos || chamado.favorito;

      return combinaPesquisa && combinaBairro && combinaFavorito;
    }).toList();
  }

  void login(String nome) {
    usuarioLogado = nome.trim().isEmpty ? 'Equipe SOS Cidade' : nome.trim();
    notificacoes.insert(0, 'Bem-vindo, $usuarioLogado. Modo offline ativado.');
    notifyListeners();
  }

  void logout() {
    usuarioLogado = null;
    notifyListeners();
  }

  Future<void> adicionarChamado(Chamado chamado) async {
    await _repository.adicionarChamado(chamado);
    notificacoes.insert(
      0,
      'Novo chamado em ${chamado.bairro}: ${chamado.titulo}',
    );
    await carregarChamados();
  }

  Future<void> concluirChamado(int id) async {
    await _repository.atualizarStatus(id, 'concluído');
    notificacoes.insert(0, 'Chamado #$id marcado como concluído.');
    await carregarChamados();
  }

  Future<void> alternarFavorito(Chamado chamado) async {
    if (chamado.id == null) return;
    await _repository.alternarFavorito(chamado.id!, !chamado.favorito);
    await carregarChamados();
  }

  Future<void> simularSincronizacao() async {
    await _repository.marcarTodosComoSincronizados();
    modoOffline = false;
    notificacoes.insert(0, 'Sincronização concluída com sucesso.');
    await carregarChamados();
  }

  Future<void> importarChamadosApiExterna() async {
    carregandoApi = true;
    modoOffline = false;
    notifyListeners();

    try {
      final data = await _apiService.fetchExternalChamados();
      final bairrosApi = ['Centro', 'Jardim América', 'Vila Nova'];

      for (var i = 0; i < data.length; i++) {
        final item = data[i] as Map<String, dynamic>;
        await _repository.adicionarChamado(
          Chamado(
            titulo: 'API externa #${item['id']}',
            descricao: item['body'].toString(),
            categoria: i.isEven ? 'infraestrutura' : 'limpeza',
            prioridade: i == 0 ? 'alta' : 'média',
            bairro: bairrosApi[i % bairrosApi.length],
            responsavel: 'Integração automática',
            status: 'aberto',
            data: DateTime.now().toIso8601String(),
            imagens: const [],
            latitude: -23.5505 + (i * 0.01),
            longitude: -46.6333 + (i * 0.01),
            sincronizado: true,
            origem: 'api',
          ),
        );
      }

      notificacoes.insert(0, 'Chamados importados da API externa.');
    } catch (e) {
      modoOffline = true;
      notificacoes.insert(
        0,
        'API indisponível. O app continua funcionando em modo offline.',
      );
    } finally {
      carregandoApi = false;
      await carregarChamados();
    }
  }

  String gerarAnaliseIa() {
    if (chamados.isEmpty) {
      return 'IA: ainda não há chamados suficientes para gerar recomendações.';
    }

    final bairroLider = rankingBairros.first;
    final categoriaLider = chamadosPorCategoria.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );

    if (totalCriticos > 0) {
      return 'IA: priorize ${bairroLider.key}. Há $totalCriticos chamados críticos e a categoria mais recorrente é ${categoriaLider.key}.';
    }

    return 'IA: ${bairroLider.key} concentra mais chamados. Reforce a equipe de ${categoriaLider.key} e acompanhe a fila de sincronização.';
  }

  bool _prioridadeCritica(String valor) {
    return valor.trim().toLowerCase() == 'crítica';
  }

  bool _statusConcluido(String valor) {
    return valor.trim().toLowerCase() == 'concluído';
  }
}
