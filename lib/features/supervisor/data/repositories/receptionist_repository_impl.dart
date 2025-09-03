import 'package:orthorec/core/network/api_client.dart';
import 'package:orthorec/features/supervisor/domain/models/receptionist.dart';
import 'package:orthorec/features/supervisor/domain/repositories/receptionist_repository.dart';

class ReceptionistRepositoryImpl implements ReceptionistRepository {
  final ApiClient _apiClient;
  final String _endpoint = '/receptionists';

  ReceptionistRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<List<Receptionist>> getAllReceptionists() async {
    final response = await _apiClient.get(_endpoint);
    final List<dynamic> data = response['data'];
    return data.map((json) => Receptionist.fromJson(json)).toList();
  }

  @override
  Future<Receptionist> getReceptionistById(String id) async {
    final response = await _apiClient.get('$_endpoint/$id');
    return Receptionist.fromJson(response['data']);
  }

  @override
  Future<Receptionist> createReceptionist(Receptionist receptionist) async {
    final response = await _apiClient.post(_endpoint, receptionist.toJson());
    return Receptionist.fromJson(response['data']);
  }

  @override
  Future<Receptionist> updateReceptionist(Receptionist receptionist) async {
    final response = await _apiClient.put(
      '$_endpoint/${receptionist.id}',
      receptionist.toJson(),
    );
    return Receptionist.fromJson(response['data']);
  }

  @override
  Future<void> deleteReceptionist(String id) async {
    await _apiClient.delete('$_endpoint/$id');
  }

  @override
  Future<List<Receptionist>> getReceptionistsByStatus(
      ReceptionistStatus status) async {
    final response =
        await _apiClient.get('$_endpoint?status=${status.toString()}');
    final List<dynamic> data = response['data'];
    return data.map((json) => Receptionist.fromJson(json)).toList();
  }

  @override
  Future<List<ReceptionistActivity>> getReceptionistActivities(
      String receptionistId) async {
    final response =
        await _apiClient.get('$_endpoint/$receptionistId/activities');
    final List<dynamic> data = response['data'];
    return data.map((json) => ReceptionistActivity.fromJson(json)).toList();
  }

  @override
  Future<void> addReceptionistActivity(
      String receptionistId, ReceptionistActivity activity) async {
    await _apiClient.post(
      '$_endpoint/$receptionistId/activities',
      activity.toJson(),
    );
  }

  @override
  Future<List<Receptionist>> searchReceptionists(String query) async {
    final response = await _apiClient.get('$_endpoint/search?q=$query');
    final List<dynamic> data = response['data'];
    return data.map((json) => Receptionist.fromJson(json)).toList();
  }
}
