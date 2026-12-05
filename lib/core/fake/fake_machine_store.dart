import 'dart:math';

/// Simula la máquina y el backend para correr la app sin API
/// (`USE_FAKE_DATA=true`). Devuelve JSON con el formato exacto del contrato,
/// así los datasources falsos pasan por los mismos DTOs que los reales.
class FakeMachineStore {
  FakeMachineStore({
    Random? random,
    DateTime Function()? now,
    this.saleProbability = 0.3,
  })  : _random = random ?? Random(),
        _now = now ?? DateTime.now {
    _seed();
  }

  /// Probabilidad de que cada consulta registre una venta nueva.
  final double saleProbability;
  final Random _random;
  final DateTime Function() _now;

  final List<Map<String, dynamic>> _lanes = [];
  final List<Map<String, dynamic>> _sales = [];
  int _nextSaleId = 1;

  static const Set<String> _paidStatuses = {'PAID', 'DELIVERED', 'FAILED'};

  Map<String, dynamic> todaySummary() {
    tick();
    final now = _now();
    final today = _salesOn(now);
    final yesterday = _salesOn(now.subtract(const Duration(days: 1)));
    final paidToday = today.where((s) => _paidStatuses.contains(s['status']));
    final paidYesterday = yesterday.where((s) => _paidStatuses.contains(s['status']));
    return {
      'date': _date(now),
      'revenue': _sum(paidToday),
      'salesCount': paidToday.length,
      'yesterdayRevenue': _sum(paidYesterday),
      'yesterdaySalesCount': paidYesterday.length,
      'machine': {'online': true, 'lastSeenAt': _iso(now)},
      'alerts': _alerts(),
      'recentSales': today.take(5).map(Map<String, dynamic>.of).toList(),
    };
  }

  List<Map<String, dynamic>> sales(DateTime date) {
    tick();
    return _salesOn(date).map(Map<String, dynamic>.of).toList();
  }

  Map<String, dynamic> sale(int id) => Map.of(_findSale(id));

  Map<String, dynamic> resolveSale(int id) {
    final sale = _findSale(id);
    sale['resolvedAt'] ??= _iso(_now());
    return Map.of(sale);
  }

  List<Map<String, dynamic>> lanes() {
    tick();
    return _lanes.map(Map<String, dynamic>.of).toList();
  }

  Map<String, dynamic> restock(int laneId, int stock) {
    final lane = _findLane(laneId);
    final capacity = lane['capacity'] as int;
    if (stock < 0 || stock > capacity) {
      throw ArgumentError.value(stock, 'stock', 'Debe estar entre 0 y $capacity');
    }
    lane['stock'] = stock;
    return Map.of(lane);
  }

  Map<String, dynamic> updateLane(int laneId, String productName, double price) {
    final lane = _findLane(laneId);
    lane['productName'] = productName;
    lane['price'] = price;
    return Map.of(lane);
  }

  /// Con probabilidad [saleProbability] vende una pieza de un carril con
  /// existencias.
  void tick() {
    if (_random.nextDouble() >= saleProbability) return;
    final available = _lanes.where((l) => (l['stock'] as int) > 0).toList();
    if (available.isEmpty) return;
    final lane = available[_random.nextInt(available.length)];
    lane['stock'] = (lane['stock'] as int) - 1;
    _addSale(lane, 'DELIVERED', _now().subtract(const Duration(seconds: 40)));
  }

  void _seed() {
    _lanes.addAll([
      _lane(1, 'Gomitas', 15, 6),
      _lane(2, 'Papas', 20, 2),
      _lane(3, 'Galletas', 18, 9),
    ]);
    final now = _now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final yesterdayMorning = startOfToday.subtract(const Duration(hours: 15));

    for (var i = 1; i <= 12; i++) {
      final lane = _lanes[_random.nextInt(_lanes.length)];
      _addSale(lane, i == 5 ? 'EXPIRED' : 'DELIVERED',
          yesterdayMorning.add(Duration(minutes: i * 37)));
    }
    for (var i = 15; i >= 1; i--) {
      var created = now.subtract(Duration(minutes: i * 17));
      if (created.isBefore(startOfToday)) {
        created = startOfToday.add(Duration(minutes: 16 - i));
      }
      final lane = _lanes[_random.nextInt(_lanes.length)];
      final status = switch (i) {
        3 => 'FAILED',
        7 => 'EXPIRED',
        _ => 'DELIVERED',
      };
      _addSale(lane, status, created);
    }
  }

  Map<String, dynamic> _lane(int id, String product, double price, int stock) => {
        'id': id,
        'number': id,
        'productName': product,
        'price': price,
        'stock': stock,
        'capacity': 10,
        'lowStockThreshold': 2,
      };

  void _addSale(Map<String, dynamic> lane, String status, DateTime createdAt) {
    final paid = _paidStatuses.contains(status);
    final id = _nextSaleId++;
    _sales.add({
      'id': id,
      'laneId': lane['id'],
      'productName': lane['productName'],
      'amount': lane['price'],
      'status': status,
      'createdAt': _iso(createdAt),
      'paidAt': paid ? _iso(createdAt.add(const Duration(seconds: 30))) : null,
      'deliveredAt':
          status == 'DELIVERED' ? _iso(createdAt.add(const Duration(seconds: 35))) : null,
      'resolvedAt': null,
      'codiReference': paid ? 'CODI${(100000 + id * 7919) % 1000000}' : null,
    });
  }

  List<Map<String, dynamic>> _alerts() {
    final alerts = <Map<String, dynamic>>[];
    for (final sale in _sales) {
      if (sale['status'] == 'FAILED' && sale['resolvedAt'] == null) {
        final amount = (sale['amount'] as num).toStringAsFixed(0);
        alerts.add({
          'type': 'PAID_NOT_DELIVERED',
          'saleId': sale['id'],
          'message': 'Pago de \$$amount sin entregar',
        });
      }
    }
    for (final lane in _lanes) {
      final stock = lane['stock'] as int;
      final number = lane['number'];
      if (stock == 0) {
        alerts.add({
          'type': 'OUT_OF_STOCK',
          'laneId': lane['id'],
          'message': 'Carril $number: vacío',
        });
      } else if (stock <= (lane['lowStockThreshold'] as int)) {
        alerts.add({
          'type': 'LOW_STOCK',
          'laneId': lane['id'],
          'message': 'Carril $number: quedan $stock',
        });
      }
    }
    return alerts;
  }

  List<Map<String, dynamic>> _salesOn(DateTime day) {
    return _sales.where((s) {
      final created = DateTime.parse(s['createdAt'] as String).toLocal();
      return created.year == day.year && created.month == day.month && created.day == day.day;
    }).toList()
      ..sort((a, b) => (b['createdAt'] as String).compareTo(a['createdAt'] as String));
  }

  Map<String, dynamic> _findSale(int id) => _sales.firstWhere(
        (s) => s['id'] == id,
        orElse: () => throw StateError('Venta $id no existe'),
      );

  Map<String, dynamic> _findLane(int id) => _lanes.firstWhere(
        (l) => l['id'] == id,
        orElse: () => throw StateError('Carril $id no existe'),
      );

  double _sum(Iterable<Map<String, dynamic>> sales) =>
      sales.fold(0.0, (total, s) => total + (s['amount'] as num).toDouble());

  String _iso(DateTime d) => d.toUtc().toIso8601String();

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
      '-${d.day.toString().padLeft(2, '0')}';
}
