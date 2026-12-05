import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';
import '../../errors/failures.dart';
import '../../utils/poller.dart';
import 'load_status.dart';

/// Base de los ViewModels que se actualizan solos cada [AppConfig.pollInterval].
/// Un fallo con datos previos conserva los datos y marca [isStale].
abstract class PollingViewModel<T> extends ChangeNotifier {
  PollingViewModel({Duration? interval, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _poller = Poller(interval: interval ?? AppConfig.pollInterval, action: refresh);
  }

  final DateTime Function() _clock;
  late final Poller _poller;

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

  @protected
  Future<T> fetch();

  Future<void> refresh() async {
    if (_data == null) {
      _status = LoadStatus.loading;
      _notify();
    }
    try {
      _data = await fetch();
      _status = LoadStatus.loaded;
      _errorMessage = null;
      _isStale = false;
      _lastUpdated = _clock();
    } catch (e) {
      _errorMessage = messageOf(e);
      if (_data == null) {
        _status = LoadStatus.error;
      } else {
        _isStale = true;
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
    super.dispose();
  }
}
