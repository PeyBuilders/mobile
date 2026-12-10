import '../dtos/profile_response_dto.dart';

abstract class ProfileRemoteDatasource {
  Future<ProfileResponseDto> getProfile();
  Future<void> updateName(Map<String, String> values);
  Future<void> updateEmail(String email);
  Future<void> deleteAccount();
}
