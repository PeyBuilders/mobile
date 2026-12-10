import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  Future<ProfileEntity> getProfile();
  Future<void> updateName(Map<String, String> values);
  Future<void> updateEmail(String email);
  Future<void> deleteAccount();
}
