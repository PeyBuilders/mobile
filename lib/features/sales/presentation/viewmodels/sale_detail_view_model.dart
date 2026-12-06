import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/usecases/get_sale_usecase.dart';
import '../../domain/usecases/resolve_sale_usecase.dart';
import 'sale_detail_status.dart';

class SaleDetailViewModel extends ChangeNotifier {
  SaleDetailViewModel({required GetSaleUseCase getSale, required ResolveSaleUseCase resolveSale})
    : _getSale = getSale,
      _resolveSale = resolveSale;

  final GetSaleUseCase _getSale;
  final ResolveSaleUseCase _resolveSale;

  SaleDetailStatus _status = SaleDetailStatus.initial;
  SaleEntity? _sale;
  String? _errorMessage;
  bool _isResolving = false;
  int? _saleId;
  bool _disposed = false;

  SaleDetailStatus get status => _status;
  SaleEntity? get sale => _sale;
  String? get errorMessage => _errorMessage;
  bool get isResolving => _isResolving;

  Future<void> load(int id) async {
    _saleId = id;
    _status = SaleDetailStatus.loading;
    _errorMessage = null;
    _notify();
    try {
      _sale = await _getSale(id);
      _status = SaleDetailStatus.loaded;
    } catch (e) {
      _errorMessage = _message(e);
      _status = SaleDetailStatus.error;
    }
    _notify();
  }

  Future<void> retry() async {
    final id = _saleId;
    if (id != null) await load(id);
  }

  /// Marca el pago sin entregar como atendido. `false` si falló.
  Future<bool> resolve() async {
    final current = _sale;
    if (current == null || _isResolving) return false;
    _isResolving = true;
    _errorMessage = null;
    _notify();
    try {
      _sale = await _resolveSale(current.id);
      return true;
    } catch (e) {
      _errorMessage = _message(e);
      return false;
    } finally {
      _isResolving = false;
      _notify();
    }
  }

  String _message(Object e) => e is Failure ? e.message : 'Sin conexión';

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
