import 'package:flutter/foundation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recommendation_entity.dart';
import '../../domain/usecases/get_recommendation_usecase.dart';
import 'recommendation_status.dart';

class RecommendationViewModel extends ChangeNotifier {
  RecommendationViewModel({
    required GetRecommendationUseCase getRecommendation,
    required this.machineId,
  }) : _getRecommendation = getRecommendation;

  final GetRecommendationUseCase _getRecommendation;
  final int machineId;

  RecommendationStatus _status = RecommendationStatus.initial;
  RecommendationEntity? _recommendation;
  String? _errorMessage;
  bool _disposed = false;

  RecommendationStatus get status => _status;
  RecommendationEntity? get recommendation => _recommendation;
  String? get errorMessage => _errorMessage;

  Future<void> ask(String question) async {
    if (_status == RecommendationStatus.loading) return;
    _status = RecommendationStatus.loading;
    notifyListeners();
    try {
      _recommendation = await _getRecommendation(machineId, question.trim());
      _status = RecommendationStatus.loaded;
    } catch (e) {
      _errorMessage = e is Failure ? e.message : 'No se pudo obtener la recomendación';
      _status = RecommendationStatus.error;
    }
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
