import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chamado.dart';
import '../providers/chamado_provider.dart';

class ChamadoCard extends StatelessWidget {
  final Chamado chamado;

  const ChamadoCard({
    super.key,
    required this.chamado,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChamadoProvider>(context, listen: false);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      chamado.titulo,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Favoritar',
                    onPressed: () => provider.alternarFavorito(chamado),
                    icon: Icon(
                      chamado.favorito ? Icons.star : Icons.star_border,
                      color: chamado.favorito ? Colors.amber : Colors.grey.shade400,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                chamado.descricao,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade700, height: 1.4),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Badge(icon: Icons.category, label: chamado.categoria, color: Theme.of(context).colorScheme.primary),
                  _Badge(icon: Icons.place, label: chamado.bairro, color: Colors.blueGrey),
                  _Badge(icon: Icons.priority_high, label: chamado.prioridade, color: _priorityColor(chamado.prioridade)),
                ],
              ),
              if (chamado.imagens.isNotEmpty) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CarouselSlider(
                    options: CarouselOptions(
                      height: 200,
                      viewportFraction: 1,
                      enableInfiniteScroll: chamado.imagens.length > 1,
                      enlargeCenterPage: true,
                    ),
                    items: chamado.imagens.map((source) {
                      final isLocalFile = !source.startsWith('http') &&
                          File(source).existsSync();

                      return isLocalFile
                          ? Image.file(
                              File(source),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : Image.network(
                              source,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  width: double.infinity,
                                  color: Colors.grey.shade200,
                                  alignment: Alignment.center,
                                  child: const Text('Imagem não carregada'),
                                );
                              },
                            );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _statusColor().withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.radio_button_checked,
                          size: 14,
                          color: _statusColor(),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          chamado.status.toUpperCase(),
                          style: TextStyle(
                            color: _statusColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: _isConcluido(chamado.status) || chamado.id == null
                        ? null
                        : () => provider.concluirChamado(chamado.id!),
                    icon: const Icon(Icons.check),
                    label: const Text('Concluir'),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor() {
    if (_isConcluido(chamado.status)) {
      return Colors.green.shade600;
    }
    switch (chamado.status.trim().toLowerCase()) {
      case 'em andamento':
        return Colors.orange.shade600;
      default:
        return Colors.red.shade600;
    }
  }

  Color _priorityColor(String prioridade) {
    switch (prioridade.toLowerCase()) {
      case 'crítica':
        return Colors.purple.shade700;
      case 'alta':
        return Colors.red.shade600;
      case 'média':
        return Colors.orange.shade600;
      default:
        return Colors.green.shade600;
    }
  }

  bool _isConcluido(String value) {
    final status = value.trim().toLowerCase();
    return status == 'concluído';
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
