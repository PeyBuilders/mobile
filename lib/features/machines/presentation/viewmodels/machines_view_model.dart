import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/machine_entity.dart';
import '../../domain/entities/machine_key_entity.dart';
import '../../domain/usecases/get_machines_usecase.dart';
import '../../domain/usecases/create_machine_usecase.dart';
import '../../domain/usecases/update_machine_usecase.dart';
import '../../domain/usecases/set_machine_active_usecase.dart';
import '../../domain/usecases/rotate_machine_key_usecase.dart';

class MachinesViewModel extends PollingViewModel<List<MachineEntity>> {
  MachinesViewModel({
    required GetMachinesUseCase getMachines,
    required CreateMachineUseCase createMachine,
    required UpdateMachineUseCase updateMachine,
    required SetMachineActiveUseCase setMachineActive,
    required RotateMachineKeyUseCase rotateKey,
  }) : _getMachines = getMachines,
       _createMachine = createMachine,
       _updateMachine = updateMachine,
       _setMachineActive = setMachineActive,
       _rotateKey = rotateKey;

  final GetMachinesUseCase _getMachines;
  final CreateMachineUseCase _createMachine;
  final UpdateMachineUseCase _updateMachine;
  final SetMachineActiveUseCase _setMachineActive;
  final RotateMachineKeyUseCase _rotateKey;
  MachineKeyEntity? _pendingKey;

  /// Entrega la clave recién generada una sola vez.
  MachineKeyEntity? takeKey() {
    final key = _pendingKey;
    _pendingKey = null;
    return key;
  }

  @override
  Future<List<MachineEntity>> fetch() => _getMachines();

  Future<bool> create(String name, String location) =>
      submit(() async => _pendingKey = await _createMachine(name, location));

  Future<bool> edit(int id, String name, String location) =>
      submit(() => _updateMachine(id, name, location));

  /// `false` si falló o si el servidor todavía no guarda coordenadas.
  Future<bool> setLocation(MachineEntity machine, GeoPoint point) async {
    final ok = await submit(
      () => _updateMachine(machine.id, machine.name, machine.locationName ?? '', point: point),
    );
    return ok && (data?.any((m) => m.id == machine.id && m.location == point) ?? false);
  }

  Future<bool> setActive(int id, bool active) => submit(() => _setMachineActive(id, active));

  Future<bool> rotateKey(int id) => submit(() async => _pendingKey = await _rotateKey(id));
}
