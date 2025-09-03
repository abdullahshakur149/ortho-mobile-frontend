import 'package:orthorec/features/supervisor/domain/models/receptionist.dart';

abstract class ReceptionistRepository {
  Future<List<Receptionist>> getAllReceptionists();
  Future<Receptionist> getReceptionistById(String id);
  Future<Receptionist> createReceptionist(Receptionist receptionist);
  Future<Receptionist> updateReceptionist(Receptionist receptionist);
  Future<void> deleteReceptionist(String id);
  Future<List<Receptionist>> getReceptionistsByStatus(
      ReceptionistStatus status);
  Future<List<ReceptionistActivity>> getReceptionistActivities(
      String receptionistId);
  Future<void> addReceptionistActivity(
      String receptionistId, ReceptionistActivity activity);
  Future<List<Receptionist>> searchReceptionists(String query);
}
