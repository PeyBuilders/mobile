import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';
import '../../errors/failures.dart';
import '../../utils/formatters.dart';
import '../../utils/poller.dart';
import 'load_status.dart';

/// Base de los ViewModels que se actualizan solos cada [AppConfig.pollInterval].
/// Un fallo con datos previos conserva los datos y marca [isStale].
/// Los cambios importantes salen por [announcements] para el lector de pantalla.
abstract class PollingViewModel<T> extends ChangeNotifier {
  PollingViewModel({Duration? interval, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _poller = Poller(interval: interval ?? AppConfig.pollInterval, action: refresh);
  }

  final DateTime Function() _clock;
  late final Poller _poller;
  final StreamController<String> _announcements = StreamController<String>.broadcast();

  LoadStatus _status = LoadStatus.initial;
  T? _data;
  String? _errorMessage;
  DateTime? _lastUpdated;
  bool _isStale = false;
  bool _disposed = false;

  LoadStatus get status => _status;
  T? get data => _data;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;
  bool get isStale => _isStale;
  bool get isPolling => _poller.isRunning;

  /// Mensajes para anunciar con el lector de pantalla.
  Stream<String> get announcements => _announcements.stream;

  @protected
  Future<T> fetch();

  /// Se llama tras cada carga exitosa con los datos anteriores (o `null`).
  @protected
  void didLoad(T? previous, T current) {}

  /// Reintento pedido por el usuario desde la pantalla de error.
  Future<void> retry() {
    if (_data == null) {
      _status = LoadStatus.loading;
      _notify();
    }
    return refresh();
  }

  Future<void> refresh() async {
    // Solo la primera carga muestra "cargando"; la consulta periódica no
    // reemplaza un error visible por el indicador.
    if (_status == LoadStatus.initial) {
      _status = LoadStatus.loading;
      _notify();
    }
    try {
      final previous = _data;
      final current = await fetch();
      if (_disposed) return;
      _data = current;
      _status = LoadStatus.loaded;
      _errorMessage = null;
      if (_isStale) announce('Conexión restablecida');
      _isStale = false;
      _lastUpdated = _clock();
      didLoad(previous, current);
    } catch (e) {
      if (_disposed) return;
      _errorMessage = messageOf(e);
      if (_data == null) {
        _status = LoadStatus.error;
      } else if (!_isStale) {
        _isStale = true;
        final since = _lastUpdated == null ? '' : ' de ${Formatters.time(_lastUpdated!)}';
        announce('Sin conexión, mostrando datos$since');
      }
    }
    _notify();
  }

  /// Reemplaza los datos con una respuesta del backend (por ejemplo, tras guardar).
  @protected
  void replaceData(T data) {
    _data = data;
    _notify();
  }

  @protected
  void announce(String message) {
    if (!_disposed) _announcements.add(message);
  }

  @protected
  String messageOf(Object error) => error is Failure ? error.message : 'Sin conexión';

  void startPolling() => _poller.start();

  void stopPolling() => _poller.stop();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _poller.stop();
    _announcements.close();
    super.dispose();
  }
}
