import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../../apis/auth_api_service.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // Core
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(),
  );

  // Services
  getIt.registerLazySingleton<AuthApiService>(
    () => AuthApiService(apiClient: getIt<ApiClient>()),
  );
}
