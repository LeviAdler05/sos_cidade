import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/chamado.dart';
import '../providers/chamado_provider.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  final titulo = TextEditingController();
  final descricao = TextEditingController();
  final bairro = TextEditingController();
  final responsavel = TextEditingController();

  String categoria = 'trânsito';
  String prioridade = 'baixa';
  XFile? imagemSelecionada;
  Position? localizacaoAtual;
  bool capturandoLocalizacao = false;
  bool capturandoImagem = false;

  @override
  void dispose() {
    titulo.dispose();
    descricao.dispose();
    bairro.dispose();
    responsavel.dispose();
    super.dispose();
  }

  Future<void> _capturarLocalizacao() async {
    setState(() => capturandoLocalizacao = true);

    try {
      final position = await LocationService().getCurrentLocation();
      setState(() {
        localizacaoAtual = position;
      });

      // Busca o bairro
      final bairroDetectado = await GeocodingService().getBairro(position);
      if (bairroDetectado.isNotEmpty) {
        bairro.text = bairroDetectado;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bairro preenchido via GPS.')),
          );
        }
      }
    } on LocationException catch (e) {
      _mostrarErro(e.message);
    } catch (e) {
      // Ignorar falha silenciosamente caso seja só erro no Geocoding
      _mostrarErro('Localização OK, erro no bairro: $e');
    } finally {
      if (mounted) {
        setState(() => capturandoLocalizacao = false);
      }
    }
  }

  Future<void> _selecionarImagem(ImageSource source) async {
    setState(() => capturandoImagem = true);

    try {
      final imagem = await picker.pickImage(source: source, imageQuality: 85);
      if (imagem != null) {
        setState(() {
          imagemSelecionada = imagem;
        });
      }
    } catch (_) {
      _mostrarErro('Não foi possível selecionar a imagem.');
    } finally {
      if (mounted) {
        setState(() => capturandoImagem = false);
      }
    }
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final temLocalizacao = localizacaoAtual != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastrar chamado'),
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: titulo,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descricao,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'trânsito', child: Text('Trânsito')),
                  DropdownMenuItem(
                    value: 'iluminação',
                    child: Text('Iluminação'),
                  ),
                  DropdownMenuItem(
                    value: 'saneamento',
                    child: Text('Saneamento'),
                  ),
                  DropdownMenuItem(
                    value: 'infraestrutura',
                    child: Text('Infraestrutura'),
                  ),
                  DropdownMenuItem(value: 'limpeza', child: Text('Limpeza')),
                ],
                onChanged: (v) => setState(() => categoria = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: prioridade,
                decoration: const InputDecoration(
                  labelText: 'Prioridade',
                  prefixIcon: Icon(Icons.priority_high),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'baixa', child: Text('Baixa')),
                  DropdownMenuItem(value: 'média', child: Text('Média')),
                  DropdownMenuItem(value: 'alta', child: Text('Alta')),
                  DropdownMenuItem(value: 'crítica', child: Text('Crítica')),
                ],
                onChanged: (v) => setState(() => prioridade = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bairro,
                decoration: const InputDecoration(
                  labelText: 'Bairro',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obrigatório' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: responsavel,
                decoration: const InputDecoration(
                  labelText: 'Responsável',
                  prefixIcon: Icon(Icons.engineering),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (imagemSelecionada != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(imagemSelecionada!.path),
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              if (imagemSelecionada != null) const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: capturandoImagem
                          ? null
                          : () => _selecionarImagem(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera),
                      label: const Text('Câmera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: capturandoImagem
                          ? null
                          : () => _selecionarImagem(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeria'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: capturandoLocalizacao ? null : _capturarLocalizacao,
                icon: capturandoLocalizacao
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.gps_fixed),
                label: Text(
                  temLocalizacao
                      ? 'Localização capturada'
                      : 'Capturar localização',
                ),
              ),
              const SizedBox(height: 8),
              if (temLocalizacao)
                Text(
                  'Lat: ${localizacaoAtual!.latitude.toStringAsFixed(5)} | '
                  'Lng: ${localizacaoAtual!.longitude.toStringAsFixed(5)}',
                ),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Salvar'),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;

                  if (localizacaoAtual == null) {
                    await _capturarLocalizacao();
                  }

                  final provider = Provider.of<ChamadoProvider>(
                    context,
                    listen: false,
                  );

                  final imagem = imagemSelecionada?.path;
                  final pos = localizacaoAtual;

                  final chamado = Chamado(
                    titulo: titulo.text.trim(),
                    descricao: descricao.text.trim(),
                    categoria: categoria,
                    prioridade: prioridade,
                    bairro: bairro.text.trim(),
                    responsavel: responsavel.text.trim().isEmpty
                        ? provider.usuarioLogado ?? 'Equipe'
                        : responsavel.text.trim(),
                    status: 'aberto',
                    data: DateTime.now().toIso8601String(),
                    imagens: imagem == null ? const [] : [imagem],
                    latitude: pos?.latitude ?? -23.5505,
                    longitude: pos?.longitude ?? -46.6333,
                  );

                  await provider.adicionarChamado(chamado);

                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
