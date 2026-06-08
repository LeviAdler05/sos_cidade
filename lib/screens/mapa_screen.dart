import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../providers/chamado_provider.dart';
import '../services/location_service.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  Position? localAtual;
  String? erro;
  bool carregando = true;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _carregarLocalizacao();
  }

  Future<void> _carregarLocalizacao() async {
    try {
      final position = await LocationService().getCurrentLocation();
      setState(() {
        localAtual = position;
        carregando = false;
      });
    } on LocationException catch (e) {
      setState(() {
        erro = e.message;
        carregando = false;
      });
    } catch (_) {
      setState(() {
        erro = 'Não foi possível carregar o mapa.';
        carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chamados = context.watch<ChamadoProvider>().chamados;

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa de chamados')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: carregando
              ? const Center(child: CircularProgressIndicator())
              : erro != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            erro!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                carregando = true;
                                erro = null;
                              });
                              _carregarLocalizacao();
                            },
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(
                            localAtual!.latitude,
                            localAtual!.longitude,
                          ),
                          initialZoom: 14.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.soscidade',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  localAtual!.latitude,
                                  localAtual!.longitude,
                                ),
                                width: 40,
                                height: 40,
                                child: const Icon(
                                  Icons.my_location,
                                  color: Colors.blue,
                                  size: 40,
                                ),
                              ),
                              ...chamados.map((chamado) {
                                return Marker(
                                  point: LatLng(
                                    chamado.latitude,
                                    chamado.longitude,
                                  ),
                                  width: 40,
                                  height: 40,
                                  child: GestureDetector(
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('${chamado.titulo} - ${chamado.bairro}'),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: const Icon(
                                      Icons.location_on,
                                      color: Colors.red,
                                      size: 40,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
        ),
      ),
      floatingActionButton: erro == null && !carregando
          ? FloatingActionButton(
              onPressed: () {
                if (localAtual != null) {
                  _mapController.move(
                    LatLng(localAtual!.latitude, localAtual!.longitude),
                    14.0,
                  );
                }
              },
              child: const Icon(Icons.my_location),
            )
          : null,
    );
  }
}
