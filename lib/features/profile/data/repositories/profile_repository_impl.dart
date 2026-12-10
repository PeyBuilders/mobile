import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._datasource);

  final ProfileRemoteDatasource _datasource;

  @override
  Future<ProfileEntity> getProfile() async => (await _datasource.getProfile()).toEntity();

  @override
  Future<void> updateName(Map<String, String> values) => _datasource.updateName(values);

  @override
  Future<void> updateEmail(String email) => _datasource.updateEmail(email);

  @override
  Future<void> deleteAccount() => _datasource.deleteAccount();
}
