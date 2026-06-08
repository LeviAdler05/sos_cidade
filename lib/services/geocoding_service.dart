import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class GeocodingException implements Exception {
  final String message;
  GeocodingException(this.message);

  @override
  String toString() => message;
}

class GeocodingService {
  /// Usa o geocodificador nativo do Android (via Google Play Services).
  /// Não faz chamadas HTTP externas — sem bloqueios de API, sem API key.
  Future<String> getBairro(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        throw GeocodingException('Nenhum endereço encontrado para esta localização.');
      }

      final place = placemarks.first;

      // subLocality  = bairro (ex: "Manaíra", "Tambaú")
      // locality     = cidade (ex: "João Pessoa")
      // subAdministrativeArea = região/distrito
      final bairro = (place.subLocality?.isNotEmpty == true ? place.subLocality : null) ??
          (place.subAdministrativeArea?.isNotEmpty == true ? place.subAdministrativeArea : null) ??
          (place.locality?.isNotEmpty == true ? place.locality : null);

      print('[GeocodingService] subLocality=${place.subLocality}, locality=${place.locality}, subAdmin=${place.subAdministrativeArea}');

      if (bairro == null || bairro.isEmpty) {
        throw GeocodingException('Bairro não identificado nesta localização.');
      }

      return bairro;
    } on GeocodingException {
      rethrow;
    } catch (e) {
      throw GeocodingException('Erro ao obter endereço: $e');
    }
  }
}
