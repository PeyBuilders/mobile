import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_name_usecase.dart';
import '../../domain/usecases/update_email_usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';

class ProfileViewModel extends PollingViewModel<ProfileEntity> {
  ProfileViewModel({
    required GetProfileUseCase getProfile,
    required UpdateNameUseCase updateName,
    required UpdateEmailUseCase updateEmail,
    required DeleteAccountUseCase deleteAccount,
  }) : _getProfile = getProfile,
       _updateName = updateName,
       _updateEmail = updateEmail,
       _deleteAccount = deleteAccount;

  final GetProfileUseCase _getProfile;
  final UpdateNameUseCase _updateName;
  final UpdateEmailUseCase _updateEmail;
  final DeleteAccountUseCase _deleteAccount;
  bool _deleted = false;

  @override
  Future<ProfileEntity> fetch() async {
    // Tras borrar la cuenta ya no hay sesión que consultar.
    if (_deleted) return data!;
    return _getProfile();
  }

  Future<bool> updateName(Map<String, String> values) => submit(() => _updateName(values));

  Future<bool> updateEmail(String email) => submit(() => _updateEmail(email));

  Future<bool> deleteAccount() => submit(() async {
    await _deleteAccount();
    _deleted = true;
  });
}
