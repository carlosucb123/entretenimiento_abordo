
class Pelicula {
  final int idPelicula;
  final String titulo;
  final String categoria;
  final String descripcion;
  final String portada;
  final String tipoVideo;
  final String urlVideo;
  final String urlTrailer;
  final String tipoTrailer;
  final bool disponible;
  final bool portadaDisponible;
  final bool trailerDisponible;

  static const String servidorMultimedia =
      'http://192.168.184.11:8080';

  Pelicula({
    required this.idPelicula,
    required this.titulo,
    required this.categoria,
    required this.descripcion,
    required this.portada,
    required this.tipoVideo,
    required this.urlVideo,
    required this.urlTrailer,
    required this.tipoTrailer,
    required this.disponible,
    required this.portadaDisponible,
    required this.trailerDisponible,
  });

  factory Pelicula.fromJson(Map<String, dynamic> json) {
    return Pelicula(
      idPelicula: int.tryParse(
            json['id_pelicula']?.toString() ?? '',
          ) ??
          0,
      titulo: json['titulo']?.toString() ?? 'Sin título',
      categoria: json['categoria']?.toString() ?? 'Sin categoría',
      descripcion:
          json['descripcion']?.toString() ?? 'Sin descripción',
      portada: json['portada']?.toString() ?? '',
      tipoVideo: json['tipo_video']?.toString() ?? '',
      urlVideo: json['url_video']?.toString() ?? '',
      urlTrailer: json['url_trailer']?.toString() ?? '',
      tipoTrailer: json['tipo_trailer']?.toString() ?? '',
      disponible: _convertirBool(json['disponible']),
      portadaDisponible:
          _convertirBool(json['portada_disponible']),
      trailerDisponible:
          _convertirBool(json['trailer_disponible']),
    );
  }

  static bool _convertirBool(dynamic valor) {
    if (valor is bool) return valor;

    return valor?.toString().toLowerCase() == 'true' ||
        valor?.toString() == '1';
  }

  String obtenerUrl(String ruta) {
    if (ruta.isEmpty) return '';

    if (ruta.startsWith('http://') ||
        ruta.startsWith('https://')) {
      return ruta;
    }

    return '$servidorMultimedia${ruta.startsWith('/') ? '' : '/'}$ruta';
  }

  String get urlPortada => obtenerUrl(portada);

  String get urlCompletaTrailer => obtenerUrl(urlTrailer);

  String get urlCompletaVideo => obtenerUrl(urlVideo);

  bool get tieneVideoDisponible {
    return disponible &&
        urlVideo.isNotEmpty &&
        !urlVideo.contains('/no-disponibles/');
  }
}
