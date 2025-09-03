import 'package:orthorec/features/supervisor/domain/models/staff_account.dart';

abstract class StaffAccountRepository {
  Future<List<StaffAccount>> getAllStaffAccounts();
  Future<StaffAccount> getStaffAccountById(String id);
  Future<StaffAccount> createStaffAccount(StaffAccount staffAccount);
  Future<StaffAccount> updateStaffAccount(StaffAccount staffAccount);
  Future<void> deleteStaffAccount(String id);
  Future<List<StaffAccount>> getStaffAccountsByRole(StaffRole role);
  Future<List<StaffAccount>> getStaffAccountsByStatus(StaffStatus status);
  Future<List<StaffActivity>> getStaffActivities(String staffId);
  Future<void> addStaffActivity(String staffId, StaffActivity activity);
  Future<void> resetStaffPassword(String staffId);
  Future<List<StaffAccount>> searchStaffAccounts(String query);
  Future<List<StaffAccount>> getStaffAccountsByDepartment(String department);
}
