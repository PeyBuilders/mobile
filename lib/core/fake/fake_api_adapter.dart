import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// API en memoria para correr la app sin backend (`USE_FAKE_DATA=true`).
/// Responde con los mismos JSON que `api_pey`, así que datasources y DTOs son
/// los reales. Cada consulta de ventas puede agregar una venta.
class FakeApiAdapter implements HttpClientAdapter {
  FakeApiAdapter({Random? random, DateTime Function()? now, this.saleProbability = 0.25})
    : _random = random ?? Random(),
      _now = now ?? DateTime.now {
    for (var i = 0; i < 3; i++) {
      _sell();
    }
  }

  final Random _random;
  final DateTime Function() _now;
  final double saleProbability;
  bool _loggedIn = false;
  int _nextId = 100;

  final Map<String, dynamic> _user = {
    'id': 1,
    'name': 'Dueño',
    'secondName': null,
    'lastName': 'De Prueba',
    'secondLastName': null,
    'email': 'dueno@correo.com',
  };

  final List<Map<String, dynamic>> _machines = [
    {
      'id': 1,
      'name': 'Expendedora 1',
      'locationName': 'Cafetería',
      'latitude': 19.432608,
      'longitude': -99.133209,
      'active': true,
      'online': true,
      'firmwareVersion': '1.0.0',
    },
    {
      'id': 2,
      'name': 'Expendedora 2',
      'locationName': 'Biblioteca',
      'latitude': 19.434950,
      'longitude': -99.136420,
      'active': true,
      'online': true,
      'firmwareVersion': '1.0.0',
    },
    {
      'id': 3,
      'name': 'Expendedora 3',
      'locationName': 'Gimnasio',
      'latitude': 19.430120,
      'longitude': -99.130480,
      'active': true,
      'online': false,
      'firmwareVersion': '1.0.0',
    },
  ];

  final List<Map<String, dynamic>> _products = [
    {'id': 1, 'name': 'Gomitas', 'description': 'Bolsa 50 g', 'active': true},
    {'id': 2, 'name': 'Papas', 'active': true},
  ];

  final List<Map<String, dynamic>> _lanes = [
    _lane(1, 1, 'Gomitas', 15.0, 8),
    _lane(2, 2, 'Papas', 18.5, 3),
  ];

  final List<Map<String, dynamic>> _sales = [];
  final List<Map<String, dynamic>> _movements = [];

  final List<Map<String, dynamic>> _refunds = [
    {
      'paymentId': 1,
      'saleId': 90,
      'laneNumber': 2,
      'outcome': 'LATE',
      'amount': 18.5,
      'status': 'PENDING',
      'trackingKey': 'PRUEBA123',
    },
  ];

  final List<Map<String, dynamic>> _viewers = [];

  Map<String, dynamic> _settings = {'notifyEmail': false, 'telegramChatId': null};

  static Map<String, dynamic> _lane(int id, int number, String? name, double? price, int stock) => {
    'laneId': id,
    'laneNumber': number,
    'productId': name == null ? null : id,
    'productName': name,
    'price': price,
    'capacity': 10,
    'lowStockThreshold': 2,
    'enabled': true,
    'stock': stock,
    'reserved': 0,
  };

  Map<String, dynamic> _withStatus(Map<String, dynamic> lane) {
    final stock = lane['stock'] as int;
    return {
      ...lane,
      'available': stock,
      'status': stock == 0
          ? 'EMPTY'
          : stock <= (lane['lowStockThreshold'] as int)
          ? 'LOW'
          : 'OK',
    };
  }

  String _timestamp() => _now().toIso8601String().split('.').first;

  void _sell() {
    final sellable = _lanes.where((l) => l['productId'] != null && (l['stock'] as int) > 0);
    if (sellable.isEmpty) return;
    final lane = sellable.elementAt(_random.nextInt(sellable.length));
    lane['stock'] = (lane['stock'] as int) - 1;
    final now = _timestamp();
    _sales.insert(0, {
      'saleId': _nextId++,
      'laneNumber': lane['laneNumber'],
      'productName': lane['productName'],
      'amount': lane['price'],
      'status': 'DELIVERED',
      'createdAt': now,
      'paidAt': now,
      'closedAt': now,
      'pendingRefundCount': 0,
    });
  }

  Map<String, dynamic> _today() {
    final delivered = _sales.where((s) => s['status'] == 'DELIVERED');
    final cents = delivered.fold<int>(0, (sum, s) => sum + ((s['amount'] as num) * 100).round());
    final pending = _refunds.where((r) => r['status'] == 'PENDING');
    return {
      'attempts': _sales.length,
      'paidCount': delivered.length,
      'revenue': cents / 100,
      'deliveredCount': delivered.length,
      'deliveryFailedCount': 0,
      'expiredCount': 0,
      'paidAfterExpiryCount': 0,
      'pendingRefundCount': pending.length,
      'pendingRefundAmount': pending.fold<num>(0, (sum, r) => sum + (r['amount'] as num)),
    };
  }

  List<Map<String, dynamic>> _productSales() => [
    for (final product in _products)
      if (_sales.any((s) => s['productName'] == product['name']))
        {
          'productId': product['id'],
          'productName': product['name'],
          'unitsSold': _sales.where((s) => s['productName'] == product['name']).length,
          'revenue':
              _sales
                  .where((s) => s['productName'] == product['name'])
                  .fold<int>(0, (sum, s) => sum + ((s['amount'] as num) * 100).round()) /
              100,
        },
  ];

  /// Devuelve `(estado, cuerpo)`.
  (int, Object?) _handle(String method, String path, Map<String, dynamic> body, Uri uri) {
    final parts = path.split('/').where((p) => p.isNotEmpty).toList();
    final ids = parts.map(int.tryParse).whereType<int>().toList();
    final route = '$method /${parts.map((p) => int.tryParse(p) == null ? p : '*').join('/')}';
    Map<String, dynamic> byId(List<Map<String, dynamic>> list, int id, [String key = 'id']) =>
        list.firstWhere((item) => item[key] == id);

    switch (route) {
      case 'POST /auth/login' || 'POST /auth/register':
        _loggedIn = true;
        _user['email'] = body['email'];
        if (body['name'] != null) {
          _user.addAll({...body}..remove('password'));
        }
        return (200, _user);
      case 'GET /auth/me':
        return _loggedIn ? (200, _user) : (401, null);
      case 'POST /auth/refresh':
        return _loggedIn ? (200, null) : (401, null);
      case 'POST /auth/logout' || 'DELETE /peoples/me':
        _loggedIn = false;
        return (204, null);
      case 'PUT /peoples/me' || 'PUT /users/me':
        _user.addAll(body);
        return (200, _user);
      case 'GET /dashboard/machines':
        return (
          200,
          [
            for (final m in _machines) {...m, 'role': 'OWNER'},
          ],
        );
      case 'GET /dashboard/machines/*/daily-sales':
        if (_random.nextDouble() < saleProbability) _sell();
        return (200, [_today()]);
      case 'GET /dashboard/machines/*/sales':
        final limit = int.parse(uri.queryParameters['limit'] ?? '50');
        return (200, _sales.take(limit).toList());
      case 'GET /dashboard/machines/*/stock':
        return (200, _lanes.map(_withStatus).toList());
      case 'POST /machines/*/recommendations':
        final available = _lanes.where((l) => l['productId'] != null && (l['stock'] as int) > 0);
        if (available.isEmpty) return (409, {'message': 'No hay productos disponibles'});
        final pick = available.first;
        return (
          200,
          {
            'laneNumber': pick['laneNumber'],
            'productName': pick['productName'],
            'price': pick['price'],
            'message': 'Te recomendamos ${pick['productName']}: está disponible ahora.',
            'source': 'SALES',
          },
        );
      case 'GET /dashboard/machines/*/product-sales':
        return (200, _productSales());
      case 'GET /machines/*/viewers':
        return (200, _viewers.where((v) => v['machineId'] == ids[0]).toList());
      case 'POST /machines/*/viewers':
        if (_viewers.any((v) => v['machineId'] == ids[0] && v['email'] == body['email'])) {
          return (409, {'message': 'Esa persona ya tiene acceso'});
        }
        _viewers.add({
          'machineId': ids[0],
          'userId': _nextId++,
          'email': body['email'],
          'createdAt': _timestamp(),
        });
        return (201, _viewers.last);
      case 'DELETE /machines/*/viewers/*':
        _viewers.removeWhere((v) => v['machineId'] == ids[0] && v['userId'] == ids[1]);
        return (204, null);
      case 'GET /machines':
        return (200, _machines);
      case 'GET /machines/*':
        return (200, byId(_machines, ids[0]));
      case 'POST /machines':
        final machine = {...body, 'id': _nextId++, 'active': true, 'online': false};
        _machines.add(machine);
        return (201, {'machine': machine, 'apiKey': 'clave-de-prueba-$_nextId'});
      case 'PUT /machines/*':
        return (200, byId(_machines, ids[0])..addAll(body));
      case 'POST /machines/*/activate' || 'POST /machines/*/deactivate':
        return (200, byId(_machines, ids[0])..['active'] = parts.last == 'activate');
      case 'POST /machines/*/rotate-key':
        return (200, {'machine': byId(_machines, ids[0]), 'apiKey': 'clave-nueva-${_nextId++}'});
      case 'GET /machines/*/events':
        return (
          200,
          [
            {'id': 1, 'type': 'BOOT', 'message': null, 'createdAt': _timestamp()},
          ],
        );
      case 'GET /products':
        return (200, _products);
      case 'POST /products':
        _products.add({...body, 'id': _nextId++, 'active': true});
        return (201, _products.last);
      case 'PUT /products/*':
        return (200, byId(_products, ids[0])..addAll(body));
      case 'POST /products/*/activate' || 'POST /products/*/deactivate':
        return (200, byId(_products, ids[0])..['active'] = parts.last == 'activate');
      case 'DELETE /products/*':
        if (_lanes.any((l) => l['productId'] == ids[0])) {
          return (409, {'message': 'El producto está en un carril; desactívalo'});
        }
        _products.removeWhere((p) => p['id'] == ids[0]);
        return (204, null);
      case 'POST /machines/*/lanes':
        if (_lanes.any((l) => l['laneNumber'] == body['laneNumber'])) {
          return (400, {'message': 'Ese número de carril ya existe'});
        }
        _lanes.add({..._lane(_nextId++, 0, null, null, 0), ...body});
        return (201, null);
      case 'PUT /machines/*/lanes/*':
        byId(_lanes, ids[1], 'laneId').addAll(body);
        return (200, null);
      case 'PUT /machines/*/lanes/*/product':
        byId(
          _lanes,
          ids[1],
          'laneId',
        ).addAll({...body, 'productName': byId(_products, body['productId'] as int)['name']});
        return (200, null);
      case 'DELETE /machines/*/lanes/*/product':
        byId(
          _lanes,
          ids[1],
          'laneId',
        ).addAll({'productId': null, 'productName': null, 'price': null});
        return (204, null);
      case 'POST /machines/*/lanes/*/enable' || 'POST /machines/*/lanes/*/disable':
        byId(_lanes, ids[1], 'laneId')['enabled'] = parts.last == 'enable';
        return (200, null);
      case 'DELETE /machines/*/lanes/*':
        _lanes.removeWhere((l) => l['laneId'] == ids[1]);
        return (204, null);
      case 'POST /machines/*/lanes/*/movements':
        final lane = byId(_lanes, ids[1], 'laneId');
        final quantity = body['quantity'] as int;
        final delta = body['type'] == 'WASTE' ? -quantity : quantity;
        final stock = (lane['stock'] as int) + delta;
        if (stock < 0 || stock > (lane['capacity'] as int)) {
          return (400, {'message': 'El resultado queda fuera de la capacidad del carril'});
        }
        lane['stock'] = stock;
        _movements.insert(0, {
          'id': _nextId++,
          'laneId': ids[1],
          'type': body['type'],
          'quantityDelta': delta,
          'reason': body['reason'],
          'createdAt': _timestamp(),
        });
        return (201, null);
      case 'GET /machines/*/lanes/*/movements':
        return (200, _movements.where((m) => m['laneId'] == ids[1]).toList());
      case 'GET /refunds':
        return (200, _refunds.where((r) => r['status'] == uri.queryParameters['status']).toList());
      case 'POST /refunds/*':
        byId(_refunds, ids[0], 'paymentId').addAll({
          'status': 'DONE',
          'refundReference': body['reference'],
          'refundedAt': _timestamp(),
        });
        return (200, null);
      case 'GET /notifications/settings':
        return (200, _settings);
      case 'PUT /notifications/settings':
        _settings = body;
        return (200, _settings);
      case 'POST /notifications/test':
        return (200, {'sent': false, 'detail': 'Modo de prueba: no se envió nada'});
      default:
        return (404, {'message': 'No encontrado'});
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.data;
    final body = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    final (status, response) = _handle(options.method, options.path, body, options.uri);
    return ResponseBody.fromString(
      jsonEncode(response),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
