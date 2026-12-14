import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/fake/fake_api_adapter.dart';
import 'package:pey_app/features/machines/data/datasources/machine_viewer_remote_datasource_impl.dart';
import 'package:pey_app/features/machines/data/repositories/machine_viewer_repository_impl.dart';
import 'package:pey_app/features/machines/domain/usecases/add_machine_viewer_usecase.dart';
import 'package:pey_app/features/machines/domain/usecases/get_machine_viewers_usecase.dart';
import 'package:pey_app/features/machines/domain/usecases/remove_machine_viewer_usecase.dart';
import 'package:pey_app/features/machines/presentation/pages/machine_viewers_page.dart';
import 'package:pey_app/features/machines/presentation/viewmodels/machine_viewers_view_model.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('el dueño da y quita el acceso de jurado', (tester) async {
    final dio = Dio()..httpClientAdapter = FakeApiAdapter();
    final repository = MachineViewerRepositoryImpl(MachineViewerRemoteDatasourceImpl(dio));
    final vm = MachineViewersViewModel(
      getViewers: GetMachineViewersUseCase(repository),
      addViewer: AddMachineViewerUseCase(repository),
      removeViewer: RemoveMachineViewerUseCase(repository),
      machineId: 1,
    );
    await tester.runAsync(vm.refresh);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: MachineViewersPage()),
      ),
    );
    expect(find.text('Nadie más ve esta máquina'), findsOneWidget);

    await tester.runAsync(() => vm.add('jurado@correo.com'));
    await tester.pumpAndSettle();
    expect(find.text('jurado@correo.com'), findsOneWidget);

    expect(await tester.runAsync(() => vm.add('jurado@correo.com')), isFalse);
    expect(vm.submitError, 'Esa persona ya tiene acceso');

    await tester.runAsync(() => vm.remove(vm.data!.single.userId));
    await tester.pumpAndSettle();
    expect(find.text('jurado@correo.com'), findsNothing);
  });
}
