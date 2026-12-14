import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/fake/fake_api_adapter.dart';
import 'package:pey_app/features/recommendations/data/datasources/recommendation_remote_datasource_impl.dart';
import 'package:pey_app/features/recommendations/data/dtos/recommendation_response_dto.dart';
import 'package:pey_app/features/recommendations/data/repositories/recommendation_repository_impl.dart';
import 'package:pey_app/features/recommendations/domain/usecases/get_recommendation_usecase.dart';
import 'package:pey_app/features/recommendations/presentation/pages/recommendation_page.dart';
import 'package:pey_app/features/recommendations/presentation/viewmodels/recommendation_view_model.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('distingue la IA de las ventas', () {
    final json = {
      'laneNumber': 2,
      'productName': 'Galletas',
      'price': 18.0,
      'message': 'Prueba unas galletas',
      'source': 'AI',
    };
    expect(RecommendationResponseDto.fromJson(json).toEntity().fromAi, isTrue);
    expect(
      RecommendationResponseDto.fromJson({...json, 'source': 'SALES'}).toEntity().fromAi,
      isFalse,
    );
  });

  testWidgets('el dueño pide una recomendación', (tester) async {
    final dio = Dio()..httpClientAdapter = FakeApiAdapter();
    final vm = RecommendationViewModel(
      getRecommendation: GetRecommendationUseCase(
        RecommendationRepositoryImpl(RecommendationRemoteDatasourceImpl(dio)),
      ),
      machineId: 1,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: RecommendationPage()),
      ),
    );

    await tester.runAsync(() => vm.ask('algo dulce'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Te recomendamos'), findsOneWidget);
    expect(find.textContaining('Sugerido por ventas'), findsOneWidget);
  });
}
