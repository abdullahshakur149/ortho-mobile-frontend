import 'package:orthorec/core/network/api_client.dart';
import 'package:orthorec/features/supervisor/domain/models/staff_account.dart';
import 'package:orthorec/features/supervisor/domain/repositories/staff_account_repository.dart';

class StaffAccountRepositoryImpl implements StaffAccountRepository {
  final ApiClient _apiClient;
  final String _endpoint = '/staff-accounts';

  StaffAccountRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<List<StaffAccount>> getAllStaffAccounts() async {
    final response = await _apiClient.get(_endpoint);
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffAccount.fromJson(json)).toList();
  }

  @override
  Future<StaffAccount> getStaffAccountById(String id) async {
    final response = await _apiClient.get('$_endpoint/$id');
    return StaffAccount.fromJson(response['data']);
  }

  @override
  Future<StaffAccount> createStaffAccount(StaffAccount staffAccount) async {
    final response = await _apiClient.post(_endpoint, staffAccount.toJson());
    return StaffAccount.fromJson(response['data']);
  }

  @override
  Future<StaffAccount> updateStaffAccount(StaffAccount staffAccount) async {
    final response = await _apiClient.put(
      '$_endpoint/${staffAccount.id}',
      staffAccount.toJson(),
    );
    return StaffAccount.fromJson(response['data']);
  }

  @override
  Future<void> deleteStaffAccount(String id) async {
    await _apiClient.delete('$_endpoint/$id');
  }

  @override
  Future<List<StaffAccount>> getStaffAccountsByRole(StaffRole role) async {
    final response = await _apiClient.get('$_endpoint?role=${role.toString()}');
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffAccount.fromJson(json)).toList();
  }

  @override
  Future<List<StaffAccount>> getStaffAccountsByStatus(
      StaffStatus status) async {
    final response =
        await _apiClient.get('$_endpoint?status=${status.toString()}');
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffAccount.fromJson(json)).toList();
  }

  @override
  Future<List<StaffActivity>> getStaffActivities(String staffId) async {
    final response = await _apiClient.get('$_endpoint/$staffId/activities');
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffActivity.fromJson(json)).toList();
  }

  @override
  Future<void> addStaffActivity(String staffId, StaffActivity activity) async {
    await _apiClient.post(
      '$_endpoint/$staffId/activities',
      activity.toJson(),
    );
  }

  @override
  Future<void> resetStaffPassword(String staffId) async {
    await _apiClient.post('$_endpoint/$staffId/reset-password', {});
  }

  @override
  Future<List<StaffAccount>> searchStaffAccounts(String query) async {
    final response = await _apiClient.get('$_endpoint/search?q=$query');
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffAccount.fromJson(json)).toList();
  }

  @override
  Future<List<StaffAccount>> getStaffAccountsByDepartment(
      String department) async {
    final response = await _apiClient.get('$_endpoint?department=$department');
    final List<dynamic> data = response['data'];
    return data.map((json) => StaffAccount.fromJson(json)).toList();
  }
}
