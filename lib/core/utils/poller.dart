import 'dart:async';

/// Ejecuta [action] de inmediato y luego cada [interval]. Si la ejecución
/// anterior sigue en curso, ese tick se salta (nunca hay dos a la vez).
class Poller {
  Poller({required this.interval, required this.action});

  final Duration interval;
  final Future<void> Function() action;

  Timer? _timer;
  bool _inFlight = false;

  bool get isRunning => _timer != null;

  void start() {
    if (isRunning) return;
    _timer = Timer.periodic(interval, (_) => _run());
    _run();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _run() async {
    if (_inFlight) return;
    _inFlight = true;
    try {
      await action();
    } catch (_) {
      // Quien consume la acción maneja sus errores; el poller sigue vivo.
    } finally {
      _inFlight = false;
    }
  }
}
