import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chamado_provider.dart';
import '../widgets/alerta_critico.dart';
import '../widgets/chamado_card.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/simple_bar_chart.dart';
import 'cadastro_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String pesquisa = '';
  String bairroSelecionado = 'Todos';
  bool apenasFavoritos = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChamadoProvider>(context);
    final chamadosFiltrados = provider.filtrarChamados(
      pesquisa: pesquisa,
      bairro: bairroSelecionado,
      apenasFavoritos: apenasFavoritos,
    );
    final bairrosFiltro = ['Todos', ...provider.bairros];
    final bairroAtual = bairrosFiltro.contains(bairroSelecionado)
        ? bairroSelecionado
        : 'Todos';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, ${provider.usuarioLogado ?? "Equipe"} 👋',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
            ),
            const Text(
              'SOS CIDADE',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.person),
            ),
          )
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Novo Chamado'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CadastroScreen()),
          );
        },
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: provider.carregarChamados,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              _PainelSuperior(provider: provider),
              if (provider.totalCriticos > 5) const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: AlertaCritico(),
              ),
              const SizedBox(height: 16),
              _Ferramentas(
                provider: provider,
                pesquisa: pesquisa,
                bairroSelecionado: bairroAtual,
                bairrosFiltro: bairrosFiltro,
                apenasFavoritos: apenasFavoritos,
                onPesquisa: (value) => setState(() => pesquisa = value),
                onBairro: (value) {
                  if (value != null) {
                    setState(() => bairroSelecionado = value);
                  }
                },
                onFavoritos: (value) {
                  setState(() => apenasFavoritos = value);
                },
              ),
              const SizedBox(height: 16),
              _DashboardAvancado(provider: provider),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Chamados Recentes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Chip(
                    label: Text('${chamadosFiltrados.length} encontrados'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (chamadosFiltrados.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Nenhum chamado encontrado', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                )
              else
                ...chamadosFiltrados.map(
                  (chamado) => ChamadoCard(chamado: chamado),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PainelSuperior extends StatelessWidget {
  final ChamadoProvider provider;

  const _PainelSuperior({required this.provider});

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        titulo: 'Aberto',
        valor: provider.statusResumo['Aberto'] ?? 0,
        icon: Icons.pending_actions,
        color: Colors.red,
      ),
      (
        titulo: 'Andamento',
        valor: provider.statusResumo['Andamento'] ?? 0,
        icon: Icons.engineering,
        color: Colors.orange,
      ),
      (
        titulo: 'Concluído',
        valor: provider.statusResumo['Concluído'] ?? 0,
        icon: Icons.check_circle,
        color: Colors.green,
      ),
      (
        titulo: 'Favoritos',
        valor: provider.totalFavoritos,
        icon: Icons.star,
        color: Colors.amber,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards
              .map(
                (card) => SizedBox(
                  width: cardWidth,
                  child: DashboardCard(
                    titulo: card.titulo,
                    valor: card.valor,
                    icon: card.icon,
                    color: card.color,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _Ferramentas extends StatelessWidget {
  final ChamadoProvider provider;
  final String pesquisa;
  final String bairroSelecionado;
  final List<String> bairrosFiltro;
  final bool apenasFavoritos;
  final ValueChanged<String> onPesquisa;
  final ValueChanged<String?> onBairro;
  final ValueChanged<bool> onFavoritos;

  const _Ferramentas({
    required this.provider,
    required this.pesquisa,
    required this.bairroSelecionado,
    required this.bairrosFiltro,
    required this.apenasFavoritos,
    required this.onPesquisa,
    required this.onBairro,
    required this.onFavoritos,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Pesquisar...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onChanged: onPesquisa,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: bairroSelecionado,
                    decoration: InputDecoration(
                      labelText: 'Filtro por Bairro',
                      prefixIcon: const Icon(Icons.location_city),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    items: bairrosFiltro
                        .map(
                          (bairro) => DropdownMenuItem(
                            value: bairro,
                            child: Text(bairro),
                          ),
                        )
                        .toList(),
                    onChanged: onBairro,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Somente favoritos',
                  onPressed: () => onFavoritos(!apenasFavoritos),
                  icon: Icon(apenasFavoritos ? Icons.star : Icons.star_border),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardAvancado extends StatelessWidget {
  final ChamadoProvider provider;

  const _DashboardAvancado({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Dashboard Avançado',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.insights, color: Theme.of(context).colorScheme.primary),
              ],
            ),
            const SizedBox(height: 16),
            SimpleBarChart(data: provider.chamadosPorCategoria),
            const Divider(height: 32),
            const Text(
              'Top 5 Bairros com Problemas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (provider.rankingBairros.isEmpty)
              const Text('Sem bairros cadastrados')
            else
              ...provider.rankingBairros.take(5).map((entry) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                    child: Text(entry.value.toString(), style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer)),
                  ),
                  title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Chamados registrados'),
                );
              }),
            const Divider(height: 32),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.tertiary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('IA Integrada', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.tertiary)),
                        const SizedBox(height: 4),
                        Text(provider.gerarAnaliseIa()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
