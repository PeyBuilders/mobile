import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/utils/poller.dart';

void main() {
  test('start ejecuta de inmediato y luego cada 5 s', () {
    fakeAsync((async) {
      var calls = 0;
      final poller = Poller(
        interval: const Duration(seconds: 5),
        action: () async => calls++,
      )..start();

      async.flushMicrotasks();
      expect(calls, 1);
      async.elapse(const Duration(seconds: 10));
      expect(calls, 3);
      expect(poller.isRunning, isTrue);
      poller.stop();
    });
  });

  test('no encima ejecuciones si la acción tarda 12 s', () {
    fakeAsync((async) {
      var calls = 0;
      var inFlight = 0;
      var maxInFlight = 0;
      final poller = Poller(
        interval: const Duration(seconds: 5),
        action: () async {
          calls++;
          inFlight++;
          if (inFlight > maxInFlight) maxInFlight = inFlight;
          await Future<void>.delayed(const Duration(seconds: 12));
          inFlight--;
        },
      )..start();

      async.elapse(const Duration(seconds: 15));
      expect(maxInFlight, 1);
      expect(calls, 2);
      poller.stop();
    });
  });

  test('stop detiene las ejecuciones', () {
    fakeAsync((async) {
      var calls = 0;
      final poller = Poller(
        interval: const Duration(seconds: 5),
        action: () async => calls++,
      )..start();
      async.flushMicrotasks();
      poller.stop();
      async.elapse(const Duration(seconds: 20));
      expect(calls, 1);
      expect(poller.isRunning, isFalse);
    });
  });

  test('start dos veces no duplica el temporizador', () {
    fakeAsync((async) {
      var calls = 0;
      final poller = Poller(
        interval: const Duration(seconds: 5),
        action: () async => calls++,
      )
        ..start()
        ..start();
      async.elapse(const Duration(seconds: 5));
      expect(calls, 2);
      poller.stop();
    });
  });
}
