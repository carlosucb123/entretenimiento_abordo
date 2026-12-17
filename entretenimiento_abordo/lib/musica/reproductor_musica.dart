
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'musica_api.dart';

class ReproductorMusica extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();

  final String token;

  Cancion? _cancionActual;
  bool _reproduciendo = false;
  bool _cargando = false;
  Duration _duracion = Duration.zero;
  Duration _posicion = Duration.zero;
  String? _error;

  Uint8List? _audioActual;

  ReproductorMusica({required this.token}) {
    _configurarReproductor();
  }

  Cancion? get cancionActual => _cancionActual;
  bool get reproduciendo => _reproduciendo;
  bool get cargando => _cargando;
  Duration get duracion => _duracion;
  Duration get posicion => _posicion;
  String? get error => _error;

  double get progreso {
    if (_duracion.inMilliseconds <= 0) return 0;

    return (_posicion.inMilliseconds /
            _duracion.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  void _configurarReproductor() {
    _audioPlayer.onPlayerStateChanged.listen((estado) {
      _reproduciendo = estado == PlayerState.playing;

      if (estado == PlayerState.playing ||
          estado == PlayerState.paused ||
          estado == PlayerState.stopped ||
          estado == PlayerState.completed) {
        _cargando = false;
      }

      notifyListeners();
    });

    _audioPlayer.onDurationChanged.listen((nuevaDuracion) {
      _duracion = nuevaDuracion;
      notifyListeners();
    });

    _audioPlayer.onPositionChanged.listen((nuevaPosicion) {
      _posicion = nuevaPosicion;
      notifyListeners();
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      _reproduciendo = false;
      _posicion = Duration.zero;
      notifyListeners();
    });
  }

  Future<void> reproducir(Cancion cancion) async {
    if (!cancion.mp3Disponible) {
      _error = 'Esta canción no tiene un archivo MP3 disponible.';
      notifyListeners();
      return;
    }

    if (cancion.idExterno.isEmpty) {
      _error = 'La canción no tiene un identificador válido.';
      notifyListeners();
      return;
    }

    _cancionActual = cancion;
    _cargando = true;
    _error = null;
    _posicion = Duration.zero;
    _duracion = Duration.zero;
    _audioActual = null;

    notifyListeners();

    try {
      await _audioPlayer.stop();

      final respuesta = await http
          .get(
            Uri.parse(cancion.urlReproduccion),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'audio/mpeg',
            },
          )
          .timeout(const Duration(minutes: 3));

      if (respuesta.statusCode == 401 ||
          respuesta.statusCode == 403) {
        throw Exception('Sesión no autorizada. Vuelve a ingresar.');
      }

      if (respuesta.statusCode != 200) {
        throw Exception(
          'No se pudo obtener el MP3. HTTP ${respuesta.statusCode}',
        );
      }

      if (respuesta.bodyBytes.isEmpty) {
        throw Exception('El archivo MP3 está vacío.');
      }

      _audioActual = respuesta.bodyBytes;

      await _audioPlayer.play(
        BytesSource(_audioActual!),
      );

      _cargando = false;
      _reproduciendo = true;
      notifyListeners();
    } catch (e) {
      _cargando = false;
      _reproduciendo = false;
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> alternarReproduccion() async {
    try {
      if (_reproduciendo) {
        await pausar();
      } else if (_cancionActual != null) {
        if (_audioActual != null) {
          await reanudar();
        } else {
          await reproducir(_cancionActual!);
        }
      }
    } catch (e) {
      _error = 'No se pudo cambiar el estado de reproducción.';
      notifyListeners();
    }
  }

  Future<void> pausar() async {
    await _audioPlayer.pause();
    _reproduciendo = false;
    notifyListeners();
  }

  Future<void> reanudar() async {
    await _audioPlayer.resume();
    _reproduciendo = true;
    notifyListeners();
  }

  Future<void> detener() async {
    await _audioPlayer.stop();

    _reproduciendo = false;
    _posicion = Duration.zero;
    _duracion = Duration.zero;
    _cancionActual = null;
    _audioActual = null;

    notifyListeners();
  }

  Future<void> cambiarPosicion(double segundos) async {
    final nuevaPosicion = Duration(
      seconds: segundos.round(),
    );

    await _audioPlayer.seek(nuevaPosicion);
  }

  String formatearDuracion(Duration duracion) {
    final minutos = duracion.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    final segundos = duracion.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    return '$minutos:$segundos';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
